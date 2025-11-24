variable "dns_zone_name" {
  type = string
}

variable "resource_group_name" {
  type = string
}

variable "a_records" {
  type = map(object({
    ttl     = number
    records = list(string)
  }))
  default = {}
}

variable "cname_records" {
  type = map(object({
    ttl    = number
    record = string
  }))
  default = {}
}

variable "txt_records" {
  type = map(object({
    ttl     = number
    records = list(string)
  }))
  default = {}
}
