variable "tenancy_id" {
  description = "OCID of the tenancy (root compartment) where the Marketplace IAM policy is created."
  type        = string
}

variable "compartment_id" {
  description = "OCID of the compartment where the temporary staging Object Storage bucket is created."
  type        = string
}

variable "policy_name" {
  description = "Name of the IAM policy allowing OCI Marketplace to manage custom images."
  type        = string
  default     = "marketplace-community-images"
}

variable "create_bucket" {
  description = "Whether to create the temporary staging Object Storage bucket used during image import."
  type        = bool
  default     = true
}

variable "bucket_name" {
  description = "Name of the temporary staging Object Storage bucket."
  type        = string
  default     = "nixos-oci-staging"
}
