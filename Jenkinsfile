pipeline {
    agent any
    environment {
        APP_REPO = 'https://github.com/FizzahFarooq/Civic.git'
        TEST_REPO = 'https://github.com/FizzahFarooq/Civic-tests.git'
    }
    stages {
        stage('Checkout Code') {
            steps {
                deleteDir()
                dir('app') { git url: "${APP_REPO}", branch: 'main' }
                dir('tests') { git url: "${TEST_REPO}", branch: 'main' }
            }
        }
        
        stage('Get Commit Email') {
            steps {
                script {
                    // Ye line GitHub commit se author ka email uthayegi (Dynamic)
                    env.AUTHOR_EMAIL = sh(script: "cd app && git log -1 --pretty=format:'%ae'", returnStdout: true).trim()
                    echo "Commit Author Email is: ${env.AUTHOR_EMAIL}"
                }
            }
        }

        stage('Deploy App') {
            steps {
                dir('app') {
                    sh 'docker compose down || true'
                    sh 'docker compose up -d --build'
                    echo "Waiting for app and database to start..."
                    sh 'sleep 15' 
                }
            }
        }

        stage('Run Selenium Tests') {
            steps {
                dir('tests') {
                    // Yahan humne -u \$(id -u):\$(id -g) -e HOME=/tmp add kiya hai taake root permission ka masla khatam ho jaye
                    sh "docker run --rm --network host -u \$(id -u):\$(id -g) -e HOME=/tmp -v \$(pwd):/tests -w /tests markhobson/maven-chrome:jdk-17 mvn clean test -DAPP_URL=http://localhost:3000"
                }
            }
        }
    }
    post {
        always {
            script {
                // Email send karna (Sirf tab jab email mili ho)
                if (env.AUTHOR_EMAIL != null && env.AUTHOR_EMAIL != "") {
                    emailext (
                        to: "${env.AUTHOR_EMAIL}",
                        subject: "Jenkins Build ${currentBuild.currentResult}: ${env.JOB_NAME}",
                        body: "Hi,\n\nYour recent push triggered the Jenkins pipeline.\n\nStatus: ${currentBuild.currentResult}\nBuild URL: ${env.BUILD_URL}\n\nRegards,\nCivicAI DevOps",
                        attachLog: true
                    )
                }
            }
        }
    }
}