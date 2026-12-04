pipeline {
    agent any

    tools {
       go "1.27.3"
    }

    triggers {
        pollSCM('H/2 * * * *')
    }

    stages {
        stage('Checkout') {
            steps {
                checkout scm
            }
        }

        stage('Test') {
            steps {
                dir('app') {
                    sh "go test ./..."
                }
            }
        }

        stage('Build') {
            steps {
                dir('app') {
                    sh "go build main.go"
                }
            }
        }

        stage('Deploy') {
            steps {
                dir('app') {
                    withCredentials([sshUserPrivateKey(
                        credentialsId: 'my-ssh-key-id',
                        keyFileVariable: 'SSH_KEY',
                        usernameVariable: 'SSH_USER'
                    )]) {
                        // Stop the previous process if it is running so scp doesn't fail with "Text file busy"
                        sh 'ssh -o StrictHostKeyChecking=no -i "$SSH_KEY" "$SSH_USER@target" "pkill -f ./main || true"'
                        sh 'scp -o StrictHostKeyChecking=no -i "$SSH_KEY" ./main "$SSH_USER@target:~"'
                    }
                }
            }
        }

        stage('Run') {
            steps {
                withCredentials([sshUserPrivateKey(
                    credentialsId: 'my-ssh-key-id',
                    keyFileVariable: 'SSH_KEY',
                    usernameVariable: 'SSH_USER'
                )]) {
                    // Use nohup and redirect stdout/stderr/stdin so SSH exits immediately while main stays alive
                    sh 'ssh -o StrictHostKeyChecking=no -i "$SSH_KEY" "$SSH_USER@target" "chmod +x ~/main && nohup ~/main > ~/app.log 2>&1 < /dev/null &"'
                }
            }
        }
    }
}
