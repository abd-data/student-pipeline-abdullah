import os
os.environ['API_BASE_URL'] = 'http://test:5000'
os.environ['S3_BUCKET'] = 'test-bucket'

def test_lambda_import():
    import importlib.util
    spec = importlib.util.spec_from_file_location('app', 'modules/lambda/scripts/app.py')
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    assert hasattr(mod, 'lambda_handler')

def test_env_vars_set():
    assert os.environ.get('API_BASE_URL') is not None
    assert os.environ.get('S3_BUCKET') is not None