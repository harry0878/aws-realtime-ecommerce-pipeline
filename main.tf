terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "us-east-1" 
}

resource "random_id" "bucket_suffix" {
  byte_length = 4
}

resource "aws_s3_bucket" "data_lake" {
  bucket = "de-streaming-project-lake-${random_id.bucket_suffix.hex}"
}

resource "aws_kinesis_stream" "raw_stream" {
  name             = "ecommerce-raw-events"
  retention_period = 24 # Data stays in the pipe for 24 hours

  stream_mode_details {
    stream_mode = "ON_DEMAND" # Automatically scales and stays cheap
  }
}

# 1. Package the Python code into a ZIP (AWS requirement for Lambda)
data "archive_file" "lambda_zip" {
  type        = "zip"
  source_file = "lambda/processor.py"
  output_path = "lambda_function_payload.zip"
}

# 2. Create the Identity Card (IAM Role) for our Lambda
resource "aws_iam_role" "iam_for_lambda" {
  name = "streaming_processor_role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"
      Principal = { Service = ["lambda.amazonaws.com", "glue.amazonaws.com"] }
    }]
  })
}

# 3. Grant the Lambda permission to access AWS services
# (Using AdministratorAccess for this project to avoid setup hurdles)
resource "aws_iam_role_policy_attachment" "lambda_admin" {
  role       = aws_iam_role.iam_for_lambda.name
  policy_arn = "arn:aws:iam::aws:policy/AdministratorAccess"
}

# 4. Define the Lambda Function
resource "aws_lambda_function" "processor_lambda" {
  filename      = "lambda_function_payload.zip"
  function_name = "stream_processor"
  role          = aws_iam_role.iam_for_lambda.arn
  handler       = "processor.lambda_handler"
  runtime       = "python3.9"

  environment {
    variables = {
      S3_BUCKET_NAME = aws_s3_bucket.data_lake.id
    }
  }
}

# 5. Connect Kinesis to Lambda (The Trigger)
resource "aws_lambda_event_source_mapping" "kinesis_trigger" {
  event_source_arn  = aws_kinesis_stream.raw_stream.arn
  function_name     = aws_lambda_function.processor_lambda.arn
  starting_position = "LATEST"
}
# 1. Create a Glue Database (A container for our metadata)
resource "aws_glue_catalog_database" "ecommerce_db" {
  name = "ecommerce_streaming_db"
}

# 2. Create a Glue Crawler to scan the S3 bucket
resource "aws_glue_crawler" "s3_crawler" {
  database_name = aws_glue_catalog_database.ecommerce_db.name
  name          = "ecommerce_s3_crawler"
  role          = aws_iam_role.iam_for_lambda.arn # Reusing the admin role for speed

  s3_target {
    path = "s3://${aws_s3_bucket.data_lake.bucket}/"
  }
}