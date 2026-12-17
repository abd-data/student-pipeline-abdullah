import boto3, json
from datetime import datetime

s3 = boto3.client('s3')
BUCKET = 'student-data-pipeline-abdullah'

# Read silver data
response = s3.list_objects_v2(Bucket=BUCKET, Prefix='silver/students/')
all_students = []
for obj in response.get('Contents', []):
    if obj['Key'].endswith('.json'):
        data = s3.get_object(Bucket=BUCKET, Key=obj['Key'])
        all_students.extend(json.loads(data['Body'].read()))

# Aggregate by course
summary = {}
for s in all_students:
    c = s['course']
    if c not in summary:
        summary[c] = {'total':0, 'grades':{'A':0,'B':0,'C':0,'D':0,'F':0}}
    summary[c]['total'] += 1
    summary[c]['grades'][s['grade']] += 1

gold = []
for course, d in summary.items():
    t = d['total']
    passing = d['grades']['A'] + d['grades']['B']
    gold.append({
        'course': course, 'total_students': t,
        'grade_a': d['grades']['A'], 'grade_b': d['grades']['B'],
        'grade_c': d['grades']['C'], 'grade_d': d['grades']['D'],
        'grade_f': d['grades']['F'],
        'pass_rate_pct': round(passing*100.0/t, 1),
        'processed_at': datetime.utcnow().isoformat()
    })

dt = datetime.utcnow().strftime('%Y-%m-%d')
s3.put_object(
    Bucket=BUCKET,
    Key=f'gold/course_summary/dt={dt}/summary.json',
    Body=json.dumps(gold, indent=2),
    ContentType='application/json'
)
print(f'Wrote {len(gold)} course summaries to gold')