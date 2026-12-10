pipeline {
    agent any

    environment {
        DOCKER_REPO = "ttl.sh/aomsubdk-cs406-app-${env.BUILD_NUMBER}"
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
                sh 'docker build -t ${DOCKER_REPO}:${IMAGE_TAG} .'
            }
        }

        stage('Push Image') {
            steps {
                sh 'docker push "${DOCKER_REPO}:${IMAGE_TAG}"'
            }
        }

        // stage('Deploy') {
        //     steps {
        //         withCredentials([sshUserPrivateKey(
        //             credentialsId: 'jenkins-auth',
        //             secretKeyVariable: 'SECRET_TEXT'
        //         )]) {
        //             sh '''
        //                 kubectl run myapp --image=${DOCKER_REPO}:${IMAGE_TAG} --port=4444  
        //             '''
        //         }
        //     }
        // }
        stage('Apply Kubernetes files') {
            steps {
                withKubeConfig([credentialsId: 'jenkins-auth', serverUrl: 'https://kubernetes:6443']) {
                    sh '''
                        kubectl delete pod myapp --ignore-not-found=true &&
                        rm -f pod.yaml &&
                        kubectl run myapp --image=${DOCKER_REPO}:${IMAGE_TAG} --port=4444 --dry-run=client -o=yaml > pod.yaml &&
                        kubectl apply -f pod.yaml
                    '''
                }
            }
        }
    }
}