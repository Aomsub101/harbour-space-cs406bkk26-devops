pipeline {
    agent any

    environment {
        PATH = "/usr/local/go/bin:${env.PATH}"
    }

    stages {
        stage('Checkout') {
            steps {
                checkout scm
            }
        }

        stage('Dependencies & Test') {
            steps {
                sh '''
                    go mod tidy
                    cat go.sum
                    go test ./...
                '''
            }
        }

        stage('Build') {
            steps {
                sh 'CGO_ENABLED=0 GOOS=linux GOARCH=amd64 go build -o myapp ./app'
            }
        }

        stage('Deploy') {
            steps {
                withCredentials([sshUserPrivateKey(credentialsId: 'target-ssh', keyFileVariable: 'KEYFILE')]) {
                    sh '''
                        ssh -i "$KEYFILE" -o StrictHostKeyChecking=no laborant@target "pkill -f ./myapp || true"
                        scp -i "$KEYFILE" -o StrictHostKeyChecking=no myapp laborant@target:~/myapp
                        ssh -i "$KEYFILE" -o StrictHostKeyChecking=no laborant@target "chmod +x ~/myapp && nohup ~/myapp > ~/app.log 2>&1 < /dev/null &"
                    '''
                }
            }
        }
    }
}