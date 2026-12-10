pipeline {
    agent any

    environment {
        // Include BUILD_NUMBER in the repo name so each build gets a unique path
        DOCKER_REPO = "ttl.sh/aomsubdk-cs406-app-${env.BUILD_NUMBER}"
        // The tag controls how long ttl.sh keeps the image (e.g., 10m, 1h, 24h)
        IMAGE_TAG   = "2h"
    }

    stages {
        stage('Checkout') {
            steps {
                checkout scm
            }
        }

        stage('Build Image') {
            steps {
                sh 'docker build -t "${DOCKER_REPO}:${IMAGE_TAG}" .'
            }
        }

        stage('Push Image') {
            steps {
                // No credentials or docker login needed for ttl.sh
                sh 'docker push "${DOCKER_REPO}:${IMAGE_TAG}"'
            }
        }

        // stage('Deploy') {
        //     steps {
        //         withCredentials([sshUserPrivateKey(
        //             credentialsId: 'target-ssh',
        //             keyFileVariable: 'SSH_KEY',
        //             usernameVariable: 'SSH_USER'
        //         )]) {
        //             sh '''
        //                 ssh -o BatchMode=yes -o StrictHostKeyChecking=yes -o IdentitiesOnly=yes \
        //                     -i "$SSH_KEY" "${SSH_USER}@docker" "
        //                     docker pull ${DOCKER_REPO}:${IMAGE_TAG} &&
        //                     (docker rm -f cs406-app || true) &&
        //                     docker run -d --name cs406-app -p 4444:4444 ${DOCKER_REPO}:${IMAGE_TAG}
        //                 "
        //             '''
        //         }
        //     }
        // }
    }
}