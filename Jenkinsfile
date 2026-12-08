pipeline {
    agent any

    environment {
        DOCKER_REPO = "docker.io/<your-docker-id>/cs406-app"
        IMAGE_TAG   = "${env.BUILD_NUMBER}"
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
                    sh 'go test ./...'
                }
            }
        }

        stage('Build Image') {
            steps {
                sh 'docker build -t ${DOCKER_REPO}:${IMAGE_TAG} .'
            }
        }

        stage('Push Image') {
            steps {
                withCredentials([usernamePassword(
                    credentialsId: 'dockerhub',
                    usernameVariable: 'HUB_USER',
                    passwordVariable: 'HUB_TOKEN'
                )]) {
                    sh '''
                        set +x
                        printf '%s' "$HUB_TOKEN" | docker login --username "$HUB_USER" --password-stdin
                        docker push "${DOCKER_REPO}:${IMAGE_TAG}"
                        docker logout
                    '''
                }
            }
        }

        stage('Deploy') {
            steps {
                sshagent(credentials: ['target-ssh']) {
                    sh '''
                        ssh -o BatchMode=yes -o StrictHostKeyChecking=yes -o IdentitiesOnly=yes laborant@docker "
                            docker pull ${DOCKER_REPO}:${IMAGE_TAG} &&
                            docker rm -f cs406-app || true &&
                            docker run -d --name cs406-app -p 4444:4444 ${DOCKER_REPO}:${IMAGE_TAG}
                        "
                    '''
                }
            }
        }
    }
}