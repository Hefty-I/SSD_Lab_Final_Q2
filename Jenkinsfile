pipeline {
    agent any
    
    environment {
        // Define environment variables
        PYTHON_VERSION = 'python3'
        VENV_PATH = 'venv'
        DEPLOY_DIR = 'C:\\deployment\\flask-app'
    }
    
    triggers {
        // Trigger the pipeline on GitHub push events
        githubPush()
    }
    
    stages {
        stage('Clone Repository') {
            steps {
                echo 'Cloning the repository from GitHub...'
                // Clone the repository from GitHub
                checkout scm
                // Alternative explicit checkout:
                // git branch: 'main', 
                //     url: 'https://github.com/your-username/your-flask-repo.git',
                //     credentialsId: 'github-credentials'
            }
        }
        
        stage('Install Dependencies') {
            steps {
                echo 'Installing Python dependencies...'
                script {
                    if (isUnix()) {
                        // For Linux/Mac
                        sh '''
                            ${PYTHON_VERSION} -m venv ${VENV_PATH}
                            . ${VENV_PATH}/bin/activate
                            pip install --upgrade pip
                            pip install -r requirements.txt
                        '''
                    } else {
                        // For Windows
                        bat '''
                            python -m venv %VENV_PATH%
                            call %VENV_PATH%\\Scripts\\activate.bat
                            python -m pip install --upgrade pip
                            pip install -r requirements.txt
                        '''
                    }
                }
            }
        }
        
        stage('Run Unit Tests') {
            steps {
                echo 'Running unit tests with pytest...'
                script {
                    if (isUnix()) {
                        // For Linux/Mac
                        sh '''
                            . ${VENV_PATH}/bin/activate
                            pytest tests/ --verbose --junit-xml=test-results.xml
                        '''
                    } else {
                        // For Windows
                        bat '''
                            call %VENV_PATH%\\Scripts\\activate.bat
                            pytest tests\\ --verbose --junit-xml=test-results.xml
                        '''
                    }
                }
            }
            post {
                always {
                    // Publish test results
                    junit 'test-results.xml'
                }
            }
        }
        
        stage('Build Application') {
            steps {
                echo 'Building the application...'
                script {
                    if (isUnix()) {
                        // For Linux/Mac
                        sh '''
                            . ${VENV_PATH}/bin/activate
                            # Create build directory
                            mkdir -p build
                            # Copy application files to build directory
                            cp -r app.py templates static requirements.txt build/
                            # Create a version file
                            echo "Build: ${BUILD_NUMBER}" > build/version.txt
                            echo "Date: $(date)" >> build/version.txt
                        '''
                    } else {
                        // For Windows
                        bat '''
                            call %VENV_PATH%\\Scripts\\activate.bat
                            REM Create build directory
                            if not exist build mkdir build
                            REM Copy application files to build directory
                            xcopy /Y /I app.py build\\
                            if exist templates xcopy /E /Y /I templates build\\templates\\
                            if exist static xcopy /E /Y /I static build\\static\\
                            xcopy /Y /I requirements.txt build\\
                            REM Create a version file
                            echo Build: %BUILD_NUMBER% > build\\version.txt
                            echo Date: %DATE% %TIME% >> build\\version.txt
                        '''
                    }
                }
            }
        }
        
        stage('Deploy Application') {
            steps {
                echo 'Deploying the application...'
                script {
                    if (isUnix()) {
                        // For Linux/Mac
                        sh '''
                            # Create deployment directory if it doesn't exist
                            mkdir -p ${DEPLOY_DIR}
                            # Copy build files to deployment directory
                            cp -r build/* ${DEPLOY_DIR}/
                            # Restart the application (example using systemd)
                            # sudo systemctl restart flask-app
                            echo "Application deployed to ${DEPLOY_DIR}"
                        '''
                    } else {
                        // For Windows
                        bat '''
                            REM Create deployment directory if it doesn't exist
                            if not exist "%DEPLOY_DIR%" mkdir "%DEPLOY_DIR%"
                            REM Copy build files to deployment directory
                            xcopy /E /Y /I build\\* "%DEPLOY_DIR%"\\
                            REM Restart the application (example using Windows service or task)
                            REM net stop FlaskAppService
                            REM net start FlaskAppService
                            echo Application deployed to %DEPLOY_DIR%
                        '''
                    }
                }
            }
        }
    }
    
    post {
        success {
            echo 'Pipeline completed successfully!'
            // You can add notifications here (email, Slack, etc.)
        }
        failure {
            echo 'Pipeline failed!'
            // You can add failure notifications here
        }
        always {
            // Clean up workspace
            echo 'Cleaning up...'
            cleanWs()
        }
    }
}
