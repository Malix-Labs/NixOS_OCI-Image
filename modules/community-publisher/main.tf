data "oci_objectstorage_namespace" "this" {
  compartment_id = var.compartment_id
}

resource "oci_identity_policy" "marketplace_community_images" {
  compartment_id = var.tenancy_id
  name           = var.policy_name
  description    = "Allow OCI Marketplace to manage custom images for Community Applications"

  statements = [
    "Allow service Marketplace to manage instance-images in tenancy",
  ]
}

resource "oci_objectstorage_bucket" "staging" {
  count          = var.create_bucket ? 1 : 0
  compartment_id = var.compartment_id
  namespace      = data.oci_objectstorage_namespace.this.namespace
  name           = var.bucket_name
  access_type    = "NoPublicAccess"
}
