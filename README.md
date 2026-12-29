# drift-test

Sample Terraform stack for testing drift detection in account 739275465833.

Resources: one security group, one S3 bucket (versioning + public access block), one IAM role with a policy attachment.
State: `s3://tf-state-739275465833-day08/drift-test/terraform.tfstate`

## Run locally
    AWS_PROFILE=Digvijay-acc terraform init
    AWS_PROFILE=Digvijay-acc terraform plan
    AWS_PROFILE=Digvijay-acc terraform apply

## Create drift to test detection
- Console: add an inbound rule (e.g. port 22 from 0.0.0.0/0) to security group `drift-test-web`.
- Or CLI: `aws s3api put-bucket-versioning --bucket drift-test-assets-739275465833 --versioning-configuration Status=Suspended`

## stacks.json entry for the detector
    "drift-test": {
      "repo_url": "https://github.com/<org>/<repo>.git", "branch": "main", "path": ".",
      "var_file": "", "state_bucket": "tf-state-739275465833-day08",
      "state_key": "drift-test/terraform.tfstate", "team": "platform",
      "account_id": "739275465833", "workflow_ref": "main"
    }
