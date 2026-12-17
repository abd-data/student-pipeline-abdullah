import boto3, json
from datetime import datetime

s3 = boto3.client('s3')
BUCKET = 'student-data-pipeline-abdullah'  # Change this!

# Read all JSON from bronze
response = s3.list_objects_v2(Bucket=BUCKET, Prefix='bronze/students/')
all_students = []
for obj in response.get('Contents', []):
    if obj['Key'].endswith('.json'):
        data = s3.get_object(Bucket=BUCKET, Key=obj['Key'])
        records = json.loads(data['Body'].read())
        if isinstance(records, dict) and 'students' in records:
            all_students.extend(records['students'])
        elif isinstance(records, list):
            all_students.extend(records)

# Deduplicate and clean
seen = set()
cleaned = []
for s in all_students:
    if s['id'] not in seen and s.get('name'):
        seen.add(s['id'])
        cleaned.append({
            'id': int(s['id']),
            'name': str(s['name']).strip(),
            'age': int(s['age']),
            'course': str(s['course']).strip(),
            'email': str(s['email']).strip(),
            'grade': str(s['grade']).strip(),
            'processed_at': datetime.utcnow().isoformat()
        })

dt = datetime.utcnow().strftime('%Y-%m-%d')
s3.put_object(
    Bucket=BUCKET,
    Key=f'silver/students/dt={dt}/students.json',
    Body=json.dumps(cleaned, indent=2),
    ContentType='application/json'
)
print(f'Transformed {len(all_students)} -> {len(cleaned)} clean records')