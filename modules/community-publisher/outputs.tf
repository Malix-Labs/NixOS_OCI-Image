output "policy_id" {
  description = "OCID of the Marketplace Community Applications IAM policy."
  value       = oci_identity_policy.marketplace_community_images.id
}

output "namespace" {
  description = "Object Storage namespace for the target compartment."
  value       = data.oci_objectstorage_namespace.this.namespace
}

output "bucket_name" {
  description = "Name of the staging Object Storage bucket (null when create_bucket is false)."
  value       = var.create_bucket ? oci_objectstorage_bucket.staging[0].name : null
}

output "bucket_id" {
  description = "OCID of the staging Object Storage bucket (null when create_bucket is false)."
  value       = var.create_bucket ? oci_objectstorage_bucket.staging[0].id : null
}
