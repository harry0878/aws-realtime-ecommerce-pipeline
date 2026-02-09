import base64
import json
import boto3
import os
from datetime import datetime

# Initialize the S3 client
s3 = boto3.client('s3')
# The bucket name is passed in via an environment variable from Terraform
BUCKET_NAME = os.environ.get('S3_BUCKET_NAME')

def lambda_handler(event, context):
    """Processes records from Kinesis and saves them to S3."""
    
    for record in event['Records']:
        # 1. Decode the Kinesis data (Base64 -> String -> JSON)
        payload = base64.b64decode(record['kinesis']['data']).decode('utf-8')
        data = json.loads(payload)
        
        # 2. Define the 'Partitioned' path (L5 Requirement)
        # Organizing by date makes data easy to query later in Athena
        now = datetime.now()
        partition_path = now.strftime("year=%Y/month=%m/day=%d")
        file_name = f"{partition_path}/{data['event_id']}.json"
        
        # 3. Write the file to S3
        print(f"Processing event: {data['event_id']}")
        s3.put_object(
            Bucket=BUCKET_NAME,
            Key=file_name,
            Body=json.dumps(data)
        )
        
    return {'statusCode': 200, 'body': f"Processed {len(event['Records'])} records."}