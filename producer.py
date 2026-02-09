import json
import random
import time
import boto3
from datetime import datetime
from faker import Faker

fake = Faker()

# 1. Initialize the Kinesis Client
# This uses the credentials you set up during 'aws configure'
kinesis_client = boto3.client('kinesis', region_name='us-east-1')

STREAM_NAME = "ecommerce-raw-events"

def generate_event():
    return {
        "event_id": fake.uuid4(),
        "user_id": random.randint(1000, 9999),
        "event_timestamp": datetime.now().isoformat(),
        "action": random.choice(['view_item', 'add_to_cart', 'remove_from_cart', 'purchase']),
        "product_id": random.randint(100, 500),
        "platform": random.choice(['mobile_app', 'web_browser', 'tablet']),
        "user_ip": fake.ipv4()
    }

if __name__ == "__main__":
    print(f"--- Sending data to Kinesis Stream: {STREAM_NAME} ---")
    try:
        while True:
            data = generate_event()
            
            # 2. This is the 'Loading Dock' that sends data to AWS
            response = kinesis_client.put_record(
                StreamName=STREAM_NAME,
                Data=json.dumps(data),
                PartitionKey=str(data["user_id"])
            )
            
            # 3. This is the confirmation message you were missing
            print(f"Sent Event: {data['event_id']} - Status: {response['ResponseMetadata']['HTTPStatusCode']} - Shard: {response['ShardId']}")
            
            time.sleep(1)
    except KeyboardInterrupt:
        print("\n--- Producer Stopped ---")