import json, os, boto3
from datetime import datetime
from urllib.request import urlopen, Request
 
s3 = boto3.client('s3')
BUCKET = os.environ.get('S3_BUCKET')
 
def lambda_handler(event, context):
    api_url = os.environ.get('API_BASE_URL')
    url = f'{api_url}/students'
    response = urlopen(Request(url), timeout=10)
    students = json.loads(response.read())
 
    dt = datetime.utcnow().strftime('%Y-%m-%d')
    ts = datetime.utcnow().strftime('%H%M%S')
    key = f'bronze/students/dt={dt}/students_{ts}.json'
 
    s3.put_object(
        Bucket=BUCKET, Key=key,
        Body=json.dumps(students, indent=2),
        ContentType='application/json'
    )
 
    return {'statusCode': 200,
            'body': json.dumps({'key': key, 'partition': f'dt={dt}'})}