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
                withCredentials([
                    sshUserPrivateKey(credentialsId: 'target-ssh',
                                        keyFileVariable: 'KEYFILE',
                                        usernameVariable: 'SSH_USER')
                ]) {
                    sh '''
                        ANSIBLE_HOST_KEY_CHECKING=False ansible-playbook \
                            -i hosts.ini \
                            --private-key="$KEYFILE" \
                            --user="$SSH_USER" \
                            playbook.yml
                    '''
                }
            }
        }
    }
}