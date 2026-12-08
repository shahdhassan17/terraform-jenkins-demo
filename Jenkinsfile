pipeline {
    agent {
        docker {
            image 'zenika/terraform-aws-cli:latest'
            args '--entrypoint=""'
        }
    }

    parameters {
        choice(name: 'TF_ENV', choices: ['dev', 'staging', 'prod'], description: 'Terraform workspace to run on')
    }

    options {
        disableConcurrentBuilds()
    }

    environment {
        AWS_CREDS = credentials('aws-creds')
        AWS_ACCESS_KEY_ID = "${env.AWS_CREDS_USR}"
        AWS_SECRET_ACCESS_KEY = "${env.AWS_CREDS_PSW}"
        AWS_DEFAULT_REGION = 'us-east-2'
    }

    stages {
        stage('Terraform Init') {
            steps {
                sh '''
                    ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)
                    STATE_BUCKET="tfstate-$ACCOUNT_ID"
                    aws s3api head-bucket --bucket "$STATE_BUCKET" 2>/dev/null || aws s3api create-bucket --bucket "$STATE_BUCKET" --create-bucket-configuration LocationConstraint="$AWS_DEFAULT_REGION"
                    aws s3api put-bucket-versioning --bucket "$STATE_BUCKET" --versioning-configuration Status=Enabled
                    terraform init -input=false -reconfigure -backend-config="bucket=$STATE_BUCKET"
                '''
            }
        }

        stage('Select Workspace') {
            steps {
                sh '''
                    terraform workspace select -or-create "$TF_ENV"
                    terraform workspace show
                '''
            }
        }

        stage('Terraform Plan') {
            steps {
                sh 'terraform plan -input=false -out=tfplan'
            }
        }

        stage('Manual Approval') {
            steps {
                timeout(time: 30, unit: 'MINUTES') {
                    input message: "Review the plan for workspace '${params.TF_ENV}'. Apply it?", ok: 'Approve'
                }
            }
        }

        stage('Terraform Apply') {
            steps {
                sh 'terraform apply -input=false -auto-approve tfplan'
            }
        }
    }
}
