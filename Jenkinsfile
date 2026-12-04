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
                                    sudo systemctl stop myapp.service || true
                                ' &&
                            scp -i "$KEYFILE" \
                                -o StrictHostKeyChecking=accept-new \
                                -o IdentitiesOnly=yes \
                                ./main "$SSH_USER@target:" &&

                            scp -i "$KEYFILE" \
                                -o StrictHostKeyChecking=accept-new \
                                -o IdentitiesOnly=yes \
                                ./myapp.service "$SSH_USER@target:/tmp/myapp.service"
                        '''
                    }
                }
            }
        }
        stage('Run'){
            steps {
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
                                sudo mv /tmp/myapp.service /etc/systemd/system/myapp.service &&
                                sudo systemctl daemon-reload &&
                                sudo systemctl enable --now myapp.service
                            '
                    '''
                }
            }
        }
    }   
}
