variable "use_emulator" {
  description = "conditionaly set when to use aws amulator on local machine"
  type        = bool
  default     = false
}

variable "region" {
  description = "AWS deployment region"
  type        = string
  default     = "us-east-1"
}

variable "github_repo" {
  description = "GitHub owner/repo trusted by the OIDC role"
  type        = string
  default     = "abodiamhe/project-bedrock"
}

variable "budget_email" {
  description = "Email for the 80% budget alert"
  type        = string
  default     = "akhigbesadiq@gmail.com" # change to your real email
}

variable "github_repo_id" {
  type    = string
  default = "1497840832" # change to your real repo id
}
variable "github_owner_id" {
  type    = string
  default = "114923763" # change to your real owner id
}