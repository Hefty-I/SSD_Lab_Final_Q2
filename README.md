# Jenkins CI/CD Pipeline for Flask Application

This project demonstrates a complete Jenkins CI/CD pipeline for a Flask web application with automated testing and deployment.

## 📋 Table of Contents

- [Project Overview](#project-overview)
- [Pipeline Stages](#pipeline-stages)
- [Prerequisites](#prerequisites)
- [Jenkins Setup](#jenkins-setup)
- [GitHub Integration](#github-integration)
- [Running the Application](#running-the-application)
- [Testing](#testing)
- [Troubleshooting](#troubleshooting)

## 🎯 Project Overview

This Flask application includes a complete CI/CD pipeline that automates:
- Code checkout from GitHub
- Dependency installation
- Unit testing with pytest
- Application building
- Deployment simulation

## 🔄 Pipeline Stages

The Jenkins pipeline consists of 5 main stages:

### 1. **Clone Repository**
- Pulls the latest code from GitHub repository
- Uses GitHub webhook integration for automatic triggering

### 2. **Install Dependencies**
- Creates a Python virtual environment
- Installs all required packages from `requirements.txt`
- Upgrades pip to the latest version

### 3. **Run Unit Tests**
- Executes pytest test suite
- Generates test reports in JUnit XML format
- Publishes test results in Jenkins UI

### 4. **Build Application**
- Creates a build directory
- Copies application files (app.py, templates, static, requirements.txt)
- Generates version information file

### 5. **Deploy Application**
- Copies build artifacts to deployment directory
- Simulates production deployment
- Can be configured to restart services

## 📦 Prerequisites

### Required Software

1. **Jenkins** (version 2.400+)
   - Download from: https://www.jenkins.io/download/

2. **Python** (version 3.8+)
   - Download from: https://www.python.org/downloads/

3. **Git**
   - Download from: https://git-scm.com/downloads

### Required Jenkins Plugins

Install these plugins via Jenkins Dashboard → Manage Jenkins → Manage Plugins:

1. **Git Plugin** - For Git repository integration
2. **GitHub Plugin** - For GitHub webhook integration
3. **Pipeline Plugin** - For pipeline support (usually pre-installed)
4. **JUnit Plugin** - For test result visualization
5. **Workspace Cleanup Plugin** - For cleaning workspace after builds

## 🚀 Jenkins Setup

### Step 1: Install Jenkins

#### On Windows:
```powershell
# Download Jenkins installer from https://www.jenkins.io/download/
# Run the installer and follow the setup wizard
# Jenkins will be available at: http://localhost:8080
```

#### On Linux:
```bash
wget -q -O - https://pkg.jenkins.io/debian/jenkins.io.key | sudo apt-key add -
sudo sh -c 'echo deb http://pkg.jenkins.io/debian-stable binary/ > /etc/apt/sources.list.d/jenkins.list'
sudo apt-get update
sudo apt-get install jenkins
sudo systemctl start jenkins
```

#### On macOS:
```bash
brew install jenkins-lts
brew services start jenkins-lts
```

### Step 2: Initial Jenkins Configuration

1. **Unlock Jenkins**
   - Navigate to `http://localhost:8080`
   - Enter the initial admin password (found in the console or initial setup file)

2. **Install Suggested Plugins**
   - Click "Install suggested plugins"
   - Wait for installation to complete

3. **Create Admin User**
   - Fill in the admin user details
   - Save and continue

### Step 3: Configure Python in Jenkins

1. Go to **Manage Jenkins** → **Global Tool Configuration**
2. If Python is not in system PATH, add it:
   - For Windows: Add `C:\Python3X\` to system PATH
   - For Linux/Mac: Python should already be in PATH

### Step 4: Install Required Plugins

1. Navigate to **Manage Jenkins** → **Manage Plugins**
2. Go to **Available** tab
3. Search and install:
   - Git plugin
   - GitHub plugin
   - Pipeline plugin
   - JUnit plugin
   - Workspace Cleanup plugin
4. Restart Jenkins after installation

## 🔗 GitHub Integration

### Step 1: Create GitHub Repository

1. Create a new repository on GitHub
2. Initialize it with a README (optional)
3. Copy the repository URL

### Step 2: Push Your Code

```bash
# Navigate to your project directory
cd "c:\Users\hassa\Downloads\University\&th semester\SSD Lab\Final"

# Initialize git repository (if not already done)
git init

# Add all files
git add .

# Commit the files
git commit -m "Initial commit with Jenkins pipeline"

# Add remote repository
git remote add origin https://github.com/YOUR_USERNAME/YOUR_REPO_NAME.git

# Push to GitHub
git push -u origin main
```

### Step 3: Create Jenkins Pipeline Job

1. **Create New Item**
   - Click "New Item" in Jenkins dashboard
   - Enter job name (e.g., "Flask-App-Pipeline")
   - Select "Pipeline"
   - Click OK

2. **Configure Pipeline**
   - **General Section:**
     - ✅ Check "GitHub project"
     - Enter your GitHub repository URL
   
   - **Build Triggers:**
     - ✅ Check "GitHub hook trigger for GITScm polling"
   
   - **Pipeline Section:**
     - Definition: Select "Pipeline script from SCM"
     - SCM: Select "Git"
     - Repository URL: Enter your GitHub repo URL
     - Credentials: Add GitHub credentials if private repo
       - Click "Add" → "Jenkins"
       - Kind: "Username with password"
       - Username: Your GitHub username
       - Password: Your GitHub Personal Access Token
     - Branch Specifier: `*/main` (or `*/master`)
     - Script Path: `Jenkinsfile`

3. **Save Configuration**

### Step 4: Configure GitHub Webhook

1. **Go to Your GitHub Repository**
   - Navigate to **Settings** → **Webhooks**
   - Click **Add webhook**

2. **Configure Webhook**
   - Payload URL: `http://YOUR_JENKINS_URL:8080/github-webhook/`
     - Example: `http://localhost:8080/github-webhook/`
     - For public access, use your public IP or domain
   - Content type: `application/json`
   - Which events: Select "Just the push event"
   - ✅ Active
   - Click **Add webhook**

3. **Test Webhook**
   - After adding, GitHub will send a test payload
   - Check if it shows a green checkmark

### Step 5: Configure Jenkins GitHub Integration

1. **Add GitHub Server** (if needed)
   - Go to **Manage Jenkins** → **Configure System**
   - Scroll to **GitHub** section
   - Click **Add GitHub Server**
   - Name: `GitHub`
   - API URL: `https://api.github.com` (default)
   - Credentials: Add GitHub Personal Access Token
     - Click **Add** → **Jenkins**
     - Kind: "Secret text"
     - Secret: Your GitHub Personal Access Token
     - ID: `github-token`
     - Description: `GitHub Token`
   - Test connection
   - Save

## 🏃 Running the Application

### Run Locally (for testing)

```bash
# Navigate to project directory
cd "c:\Users\hassa\Downloads\University\&th semester\SSD Lab\Final"

# Create virtual environment
python -m venv venv

# Activate virtual environment
# On Windows:
venv\Scripts\activate
# On Linux/Mac:
source venv/bin/activate

# Install dependencies
pip install -r requirements.txt

# Run the application
python app.py
```

Access the application at: `http://localhost:5000`

### Run via Jenkins Pipeline

1. **Trigger Build Manually**
   - Go to your Jenkins job
   - Click "Build Now"
   - Watch the pipeline stages execute

2. **Automatic Triggering**
   - Make any change to your code
   - Commit and push to GitHub
   - Jenkins will automatically trigger the build

## 🧪 Testing

### Run Tests Locally

```bash
# Activate virtual environment
venv\Scripts\activate  # Windows
# source venv/bin/activate  # Linux/Mac

# Run pytest
pytest tests/ --verbose

# Run with coverage
pytest tests/ --cov=app --cov-report=html
```

### Test Coverage

The test suite includes:
- ✅ Home page loading
- ✅ Task display functionality
- ✅ Health check endpoint
- ✅ API endpoints (GET, POST, PUT, DELETE)
- ✅ Error handling
- ✅ Task operations

### View Test Results in Jenkins

1. After pipeline execution, click on the build number
2. Click "Test Result"
3. View detailed test reports and trends

## 🔧 Troubleshooting

### Common Issues

#### 1. Python not found in Jenkins
**Solution:**
```bash
# Add Python to system PATH
# Windows: System Properties → Environment Variables → Path
# Add: C:\Python3X\ and C:\Python3X\Scripts\

# Or specify Python path in Jenkinsfile:
environment {
    PYTHON_HOME = 'C:\\Python39'
    PATH = "${PYTHON_HOME};${PYTHON_HOME}\\Scripts;${env.PATH}"
}
```

#### 2. GitHub webhook not triggering builds
**Solution:**
- Check webhook delivery in GitHub (Settings → Webhooks → Recent Deliveries)
- Ensure Jenkins URL is accessible from GitHub
- Verify "GitHub hook trigger" is enabled in Jenkins job
- Check Jenkins system log for webhook errors

#### 3. Permission denied during deployment
**Solution:**
```bash
# Windows: Run Jenkins as Administrator
# Linux: Give Jenkins user appropriate permissions
sudo chown -R jenkins:jenkins /var/www/flask-app
```

#### 4. Tests failing in Jenkins but passing locally
**Solution:**
- Check Python version consistency
- Ensure all dependencies are in requirements.txt
- Check for environment-specific issues
- Review Jenkins console output for detailed errors

#### 5. Virtual environment not activating in Jenkins
**Solution:**
```groovy
// In Jenkinsfile, use full paths:
bat '''
    python -m venv venv
    call venv\\Scripts\\activate.bat && python -m pip install -r requirements.txt
'''
```

### Jenkins Console Output

To debug issues:
1. Go to Jenkins job
2. Click on the failing build number
3. Click "Console Output"
4. Review the complete log

## 📁 Project Structure

```
Flask-App-Pipeline/
├── Jenkinsfile              # Jenkins pipeline definition
├── app.py                   # Flask application
├── requirements.txt         # Python dependencies
├── deploy.bat              # Windows deployment script
├── deploy.sh               # Linux/Mac deployment script
├── templates/
│   └── index.html          # HTML template
├── tests/
│   └── test_app.py         # Pytest test suite
└── README.md               # This file
```

## 🔐 Security Best Practices

1. **Never commit sensitive data**
   - Use Jenkins credentials for passwords/tokens
   - Add `.env` files to `.gitignore`

2. **Use HTTPS for GitHub webhooks**
   - Configure SSL/TLS for Jenkins
   - Use secret tokens for webhook validation

3. **Restrict Jenkins access**
   - Enable security in Jenkins
   - Use role-based access control
   - Keep Jenkins and plugins updated

## 📚 Additional Resources

- [Jenkins Documentation](https://www.jenkins.io/doc/)
- [Jenkins Pipeline Syntax](https://www.jenkins.io/doc/book/pipeline/syntax/)
- [GitHub Webhooks Guide](https://docs.github.com/en/developers/webhooks-and-events/webhooks)
- [Flask Documentation](https://flask.palletsprojects.com/)
- [Pytest Documentation](https://docs.pytest.org/)

## 📝 Pipeline Workflow

```
GitHub Push → Webhook Trigger → Jenkins Pipeline
    ↓
1. Clone Repository (Git checkout)
    ↓
2. Install Dependencies (pip install)
    ↓
3. Run Unit Tests (pytest)
    ↓
4. Build Application (package files)
    ↓
5. Deploy Application (copy to target directory)
    ↓
Success/Failure Notification
```

## 🎓 Learning Outcomes

By completing this project, you will:
- ✅ Understand CI/CD pipeline concepts
- ✅ Configure Jenkins from scratch
- ✅ Integrate GitHub with Jenkins
- ✅ Write Jenkinsfile for pipeline as code
- ✅ Implement automated testing
- ✅ Simulate deployment processes
- ✅ Handle build artifacts and test reports

## 📞 Support

If you encounter issues:
1. Check the [Troubleshooting](#troubleshooting) section
2. Review Jenkins console output
3. Check GitHub webhook deliveries
4. Verify all prerequisites are installed

---

**Happy Building! 🚀**
