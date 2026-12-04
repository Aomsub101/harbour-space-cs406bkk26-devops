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
                        credentialsId: 'target-ssh',
                        keyFileVariable: 'SSH_KEY',
                        usernameVariable: 'SSH_USER'
                    )]) {
                        sh 'scp -o StrictHostKeyChecking=no -i "$SSH_KEY" ./main "$SSH_USER@target:~"'
                    }
                }
            }
        }
    }   
}
