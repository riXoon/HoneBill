variable "project_name" {
  type        = string
  description = "The name of the project"
  default     = "honebill"
}

variable "environment" {
  type        = string
  description = "The environment of the project"
  default     = "dev"
}

variable "az" {
  type        = string
  description = "The availability zone of the project"
  default     = "ap-southeast-1a"
}

variable "secondary_az"{
    type        = string
    description = "The secondary availability zone of the project"
    default     = "ap-southeast-1b"
}