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
                sh 'docker build -t "${DOCKER_REPO}:${IMAGE_TAG}" .'
            }
        }

        stage('Push Image') {
            steps {
                sh 'docker push "${DOCKER_REPO}:${IMAGE_TAG}"'
            }
        }

        stage('Deploy to Kubernetes') {
            steps {
                withCredentials([string(credentialsId: 'jenkins-auth', variable: 'KUBE_TOKEN')]) {
                    sh '''
                        sed -i "s|IMAGE_PLACEHOLDER|${DOCKER_REPO}:${IMAGE_TAG}|g" pod.yaml &&
                        cat pod.yaml &&
                        cat service.yaml &&
                        kubectl delete pod myapp --ignore-not-found=true --token="$KUBE_TOKEN" --server=https://kubernetes:6443 --insecure-skip-tls-verify=true &&
                        kubectl apply -f pod.yaml --token="$KUBE_TOKEN" --server=https://kubernetes:6443 --insecure-skip-tls-verify=true &&
                        kubectl apply -f service.yaml --token="$KUBE_TOKEN" --server=https://kubernetes:6443 --insecure-skip-tls-verify=true
                    '''
                }
            }
        }
    }
}