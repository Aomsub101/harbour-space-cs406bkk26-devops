pipeline {
    agent any

    environment {
        EC2_HOST = "YOUR_EC2_PUBLIC_IP" // Replace with terraform output -raw ec2_public_ip
        EC2_USER = "ubuntu"
    }

    stages {
        stage('Checkout') {
            steps {
                checkout scm
            }
        }

        stage('Test') {
            steps {
                sh 'go test ./...'
            }
        }

        stage('Build') {
            steps {
                sh 'CGO_ENABLED=0 GOOS=linux GOARCH=amd64 go build -o main ./app'
            }
        }

        stage('Deploy to EC2') {
            steps {
                withCredentials([sshUserPrivateKey(credentialsId: 'aws-ec2-ssh', keyFileVariable: 'SSH_KEY')]) {
                    sh '''
                        ssh -i "$SSH_KEY" -o StrictHostKeyChecking=no ${EC2_USER}@${EC2_HOST} "sudo systemctl stop myapp || true"
                        scp -i "$SSH_KEY" -o StrictHostKeyChecking=no main ${EC2_USER}@${EC2_HOST}:/home/${EC2_USER}/main
                        scp -i "$SSH_KEY" -o StrictHostKeyChecking=no app/myapp.service ${EC2_USER}@${EC2_HOST}:/tmp/myapp.service
                        ssh -i "$SSH_KEY" -o StrictHostKeyChecking=no ${EC2_USER}@${EC2_HOST} "
                            chmod +x /home/${EC2_USER}/main &&
                            sudo mv /tmp/myapp.service /etc/systemd/system/myapp.service &&
                            sudo systemctl daemon-reload &&
                            sudo systemctl enable --now myapp &&
                            sudo systemctl restart myapp
                        "
                    '''
                }
            }
        }
    }
}