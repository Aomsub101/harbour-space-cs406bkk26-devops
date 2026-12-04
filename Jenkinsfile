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
        stage('Deploy') {
            steps {
                dir('app') {
                    withCredentials([
                        sshUserPrivateKey(credentialsId: 'target-ssh',
                                        keyFileVariable: 'KEYFILE',
                                        usernameVariable: 'SSH_USER')
                    ]) {
                        sh '''
                            ssh -i "$KEYFILE" \
                                -o StrictHostKeyChecking=accept-new \
                                -o IdentitiesOnly=yes \
                                "$SSH_USER@target" '
                                    sudo systemctl stop app.service || true
                                ' &&
                            scp -i "$KEYFILE" \
                                -o StrictHostKeyChecking=accept-new \
                                -o IdentitiesOnly=yes \
                                ./main "$SSH_USER@target:" &&

                            scp -i "$KEYFILE" \
                                -o StrictHostKeyChecking=accept-new \
                                -o IdentitiesOnly=yes \
                                ./app.service "$SSH_USER@target:/tmp/app.service"
                        '''
                    }
                }
            }
        }
        stage('Run'){
            withCredentials([
                    sshUserPrivateKey(credentialsId: 'target-ssh',
                                    keyFileVariable: 'KEYFILE',
                                    usernameVariable: 'SSH_USER')
                ]) {
                    sh '''
                        ssh -i "$KEYFILE" \
                            -o StrictHostKeyChecking=accept-new \
                            -o IdentitiesOnly=yes \
                            "$SSH_USER@target" '
                                chmod +x /home/laborant/main &&
                                sudo mv /tmp/app.service /etc/systemd/system/app.service &&
                                sudo systemctl daemon-reload &&
                                sudo systemctl start app.service
                            '
                    '''
            }
        }
    }   
}
