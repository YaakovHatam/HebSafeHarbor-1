# Deploying HebSafeHarbor on Google Cloud Platform (GCP) with Terraform
gcloud auth login
gcloud config set project data-test-404510

gcloud artifacts repositories create ner-docker-repo --repository-format=docker --location=europe-north2 --description="NER Docker repository"

Crucial: You must have built and pushed your server and demo images to your Artifact Registry repository. The variables.tf file assumes they are:

europe-north2-docker.pkg.dev/data-test-404510/ner-docker-repo/server:latest

europe-north2-docker.pkg.dev/data-test-404510/ner-docker-repo/demo:latest

If your image names or tags are different, you must update the variables.tf file or override them at runtime.

To push your images:

# Configure Docker auth
gcloud auth configure-docker europe-north2-docker.pkg.dev

# Build, tag, and push server
docker build -t europe-north2-docker.pkg.dev/data-test-404510/ner-docker-repo/server:latest .
docker push europe-north2-docker.pkg.dev/data-test-404510/ner-docker-repo/server:latest

# Build, tag, and push demo
docker build -t europe-north2-docker.pkg.dev/data-test-404510/ner-docker-repo/demo:latest ./demo
docker push europe-north2-docker.pkg.dev/data-test-404510/ner-docker-repo/demo:latest


How to Deploy

Save the main.tf, variables.tf, and outputs.tf files in a new directory.

Open your terminal in that directory.

Initialize Terraform:

terraform init

gcloud auth application-default login

(Optional) Plan the deployment:

terraform plan


Apply the configuration:

terraform apply


Type yes when prompted to approve the changes.

After Deployment

Terraform will output the public URL for your demo service. You can access your application there!

Outputs:

demo_service_url = "[https://demo-....run.app](https://demo-....run.app)"
server_service_url = "[https://server-....run.app](https://server-....run.app)"


## 1
[YOUR-PROJECT-ID] = data-test-404510
[MY-REPO-NAME] = ner-docker-repo
[YOUR-REGION] = europe-north2
[YOUR-IMAGE-NAME] = ner-web-app


## 2
gcloud auth login

gcloud projects list

gcloud config set project [YOUR-PROJECT-ID]

`gcloud config set project data-test-404510`

gcloud services enable artifactregistry.googleapis.com run.googleapis.com

## 3
gcloud artifacts repositories create [MY-REPO-NAME] \
    --repository-format=docker \
    --location=[YOUR-REGION] \
    --description="My Docker repository"

Example: `gcloud artifacts repositories create ner-docker-repo --repository-format=docker --location=europe-north2 --description="NER Docker repository"`

## 4

gcloud auth configure-docker [YOUR-REGION]-docker.pkg.dev

Example: `gcloud auth configure-docker europe-north2-docker.pkg.dev`

## 5
## Define your image name and path
export IMAGE_PATH="[YOUR-REGION]-docker.pkg.dev/[YOUR-PROJECT-ID]/[MY-REPO-NAME]/[YOUR-IMAGE-NAME]:latest"

Example: `export IMAGE_PATH="europe-north2-docker.pkg.dev/data-test-404510/ner-docker-repo/ner-web-app:latest"`

### 1. Build the image
docker build -t $IMAGE_PATH .

### 2. Push the image to Artifact Registry
docker push $IMAGE_PATH

## 6
gcloud run deploy [YOUR-SERVICE-NAME] \
    --image=$IMAGE_PATH \
    --region=[YOUR-REGION] \
    --allow-unauthenticated

Example: `gcloud run deploy my-web-app --image=$IMAGE_PATH --region=europe-north2 --allow-unauthenticated`