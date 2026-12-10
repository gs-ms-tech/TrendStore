The Project workflow:

Developer → GitHub → Jenkins → Build → Test → Push Image → Deploy to Kubernetes Jenkins → Docker Build → DockerHub → AWS EKS → Kubernetes Deployment → LoadBalancer → Browser

Ensure below steps before deployment:
1.Launch EC2 instance. (create a user, attach administracter access and attach that user in ec2 instances)
2.Git installed
3.Docker installed
4.Jenkins installed.
5.kubernaties cluster
6.Git hub and jenkins webhook connection.
7.Docker hub and AWS credentials updated on Jenkins.
8.IAM - user creation and attach required policy.
9.Git hub -below files should be present: Dockerfile Jenkinsfile deployment.yaml service.yaml dist/

Clone the below mentioned repository to local or EC2 server.
Repo URL : https://github.com/Vennilavanguvi/Trend.git

Dockerize the application by creating Dockerfile

installed docker and nginx

Dockerfile:

FROM nginx:alpine
WORKDIR /usr/share/nginx/html
RUN rm -rf ./*
COPY dist/ /usr/share/nginx/html/
EXPOSE 80
CMD ["nginx", "-g", "daemon off;"]
Build the Docker image:
docker build -t trendstore:v1 .

Run the container:
docker run -d -p 3000:80 -name trendstore trendstore:v1

Access:
http://http://13.235.73.168:3000//

Terraform:

Intalled Terraform locally to create infrastructure:

Verify:
aws --version

Configure AWS
Use an approved AWS authentication method, preferably an IAM role or temporary credentials.

aws configure

Define infrastructure in main.tf to create VPC, IAM, EC2 with Jenkins, etc.

Execute Terraform as follow the below commands
terraform init
terraform fmt
terraform validate
terraform plan
terraform apply

DockerHub: Push the code to GitHub
Objective: Store your complete DevOps project in GitHub.
Create a new GitHub repository and Your repository should eventually contain all the required files to build the project.

Kubernetes:
Prerequisites
- AWS account with permission to create EKS resources.
- AWS CLI installed.
- kubectl installed.
- eksctl installed.

Check the versions:
aws --version
kubectl version --client
eksctl version

Setup the Kubernetes in AWS EKS and EKS cluster is running as successfully and confirm.

 ap-south-1
Default output format [None]:
ubuntu@ip-172-31-6-186:~$ eksctl create cluster \
  --name trend-tasks-cluster \
  --region ap-south-1 \
  --node-type t3.micro \
  --nodes 2 \
  --managed

eks-deployment.yaml

apiVersion: apps/v1
kind: Deployment
metadata:
  name: trend-tasks-app
  labels:
    app: trend-tasks-app
spec:
  replicas: 2
  selector:
    matchLabels:
      app: trend-tasks-app
  template:
    metadata:
      labels:
        app: trend-tasks-app
    spec:
      containers:
        - name: webserver
          image: 755606277751/webserver:v1
          ports:
            - containerPort: 3000

service.yaml

apiVersion: v1
kind: Service
metadata:
  name: trend-tasks-service
spec:
  type: LoadBalancer
  selector:
    app: trend-tasks-app
  ports:
    - protocol: TCP
      port: 80
      targetPort: 3000

Jenkinsfile

pipeline {
    agent any

    environment {
        DOCKERHUB_REPO = "755606277751/webserver"
        IMAGE_TAG = "${BUILD_NUMBER}"
        AWS_REGION = "ap-south-1"
        EKS_CLUSTER = "my-eks-cluster"
    }

    stages {



        stage("Build"){
            steps {
                script {
                    sh "docker build -t webserver ."
                }
            }
        }

        stage("Login to DockerHub") {
            steps {
                withCredentials([usernamePassword(
                    credentialsId: 'dockerhub-credentials',
                    usernameVariable: 'DOCKER_USER',
                    passwordVariable: 'DOCKER_PASS')]) {
                    sh "echo $DOCKER_PASS | docker login -u $DOCKER_USER --password-stdin"
                }
            }
        }

        stage("Tag & Push Docker Image") {
            steps {
                sh """
                docker tag webserver $DOCKERHUB_REPO:$IMAGE_TAG
                docker push $DOCKERHUB_REPO:$IMAGE_TAG
                """
            }
        }

        stage("Deploy to EKS") {
            steps {
                script {
                withCredentials([[$class: 'AmazonWebServicesCredentialsBinding',
                                  credentialsId: 'aws-credentials']]) {

                    sh """
                    aws eks --region $AWS_REGION update-kubeconfig --name $EKS_CLUSTER



                    kubectl --kubeconfig=/var/lib/jenkins/.kube/config apply -f eks-deployment.yaml
                    kubectl --kubeconfig=/var/lib/jenkins/.kube/config apply -f service.yaml
                    """
                   }
                }
            }
        }
    }
}

Jenkins:
Install and configure Jenkins
Connect to the Jenkins EC2 instance through SSH.

Install Java:
sudo apt update
sudo apt install fontconfig openjdk-21-jre -y

Install Jenkins using the official instructions:
https://www.jenkins.io/doc/book/installing/linux/?utm_source=chatgpt.com

Start Jenkins:
sudo systemctl enable jenkins
sudo systemctl start jenkins

Check:
sudo systemctl status jenkins
Open Jenkins: http://43.204.236.153:8080/

Install Jenkins and necessary plugins (Docker, Git, Kubernetes, Pipeline) for build, push &deploy applications.
Go to:
Manage Jenkins → Plugins → Available Plugins

Install Docker on Jenkins EC2

Allow the Jenkins service to access Docker:
sudo usermod -aG docker jenkins
sudo systemctl restart jenkins

Add github and dockerhub credentials in Jenkins

Setup Github and jenkins integration using github webhook build trigger for auto build for every commit.

Configure GitHub webhook
Open your GitHub repository.

Navigate to:
Settings → Webhooks → Add webhook

Configure:
Field	           Value
Payload       - URL	http://JENKINS-PUBLIC-IP:8080/github-webhook/
Content type	 - application/json
Events	       - Just the push event
Active	       - Enabled

In Jenkins job configuration, enable the GitHub hook trigger option.

Create a declarative pipeline script and pipeline project to build, push & deploy using CI-CD.

1. Open Jenkins dashboard.
2. Select New Item.
3. Enter name: TrendStore-CI-CD.
4. Select Pipeline.
5. Click OK.
6. Navigate to Pipeline section.
7. Select Pipeline script from SCM.
8. SCM: Git.
9. Repository URL:

Monitoring:
Setup a monitoring system to check the health of the cluster or application (opensource) is highly appreciable.

Promethesus:

EC2 -Prometheus agent install, config file - scrap - add application server host/9100 (port) then install grapana. open url with 3000 port. while connecting the test prometesus should open. EC2 - APP -Node exporter install
Connections: Jenkins - Github project -project url (https://github.com/gs-ms-tech/TrendStore) repository name -->Triggeres---> definition-->Pipeline script from scm -->need to give repository url branch -select main, script path --jenkins file name should match.
