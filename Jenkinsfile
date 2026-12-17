pipeline {
    agent any
    environment {
        AWS_PROFILE = 'aws-data-engineering-abdullah'
        AWS_REGION  = 'eu-west-2'
    }
    stages {
        stage('Checkout') {
            steps {
                checkout scm
                echo 'Code pulled from Git'
            }
        }

stage('Validate') {
            steps {
                sh 'python3 -m pytest tests/ -v'
                dir('terraform') {
                    sh 'terraform init -backend=false'
                    sh 'terraform validate'
                }
                echo 'Validation passed'
            }
        }

        stage('Terraform Plan') {
            steps {
                dir('terraform') {
                    sh 'terraform init'
                    sh 'terraform plan -out=tfplan'
                }
            }
        }

        stage('Terraform Apply') {
            when { branch 'main' }
            steps {
                dir('terraform') {
                    sh 'terraform apply -auto-approve tfplan'
                }
                echo 'Infrastructure deployed to AWS!'
            }
        }

        stage('Smoke Test') {
            when { branch 'main' }
            steps {
                sh '''
                    echo "Triggering pipeline smoke test..."
                    STATE_MACHINE_ARN=$(cd terraform && terraform output -raw state_machine_arn)
                    aws stepfunctions start-execution \\
                      --state-machine-arn $STATE_MACHINE_ARN \\
                      --region $AWS_REGION \\
                      --profile $AWS_PROFILE
                    echo "Step Functions started — pipeline is running!"
                '''
            }
        }
    }

    post {
        success { echo 'Data pipeline infrastructure deployed!' }
        failure { echo 'Deployment failed — check Terraform logs' }
        always  { echo "Build #${env.BUILD_NUMBER} completed" }
    }
}