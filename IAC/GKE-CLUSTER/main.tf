terraform {
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 6.11" # ✅ use latest stable (7.x also available)
    }
  }

  required_version = ">= 1.6.0"
}

provider "google" {
  project = "project-id"
  region  = "us-central1"
  zone    = "us-central1-f"
}

# Custom VPC
resource "google_compute_network" "vpc" {
  name                    = "custom-vpc-test-iac"
  auto_create_subnetworks = false
}

# Subnet for GKE
resource "google_compute_subnetwork" "subnet" {
  name          = "gke-subnet-iac"
  ip_cidr_range = "10.10.0.0/16"
  region        = "us-central1"
  network       = google_compute_network.vpc.id
}

# GKE Cluster (without default node pool)
resource "google_container_cluster" "cluster" {
  name                     = "gke-test-cluster-iac"
  location                 = "us-central1-f"
  initial_node_count       = 1
  project                  = "nice-union-463416-q6"
  remove_default_node_pool = true
  networking_mode          = "VPC_NATIVE"
  network                  = google_compute_network.vpc.name
  subnetwork               = google_compute_subnetwork.subnet.name
}

# GKE Node Pool
resource "google_container_node_pool" "cluster_node_pool" {
  name       = "gke-test-node-pool-iac"
  location   = "us-central1-f"
  cluster    = google_container_cluster.cluster.name
  node_count = 4

  node_config {
    machine_type = "e2-medium"
    disk_type    = "pd-standard"
    disk_size_gb = 100

    oauth_scopes = [
      "https://www.googleapis.com/auth/cloud-platform",
    ]
  }
}
