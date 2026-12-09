#Region donde se desplegarán los recursos
variable "region" {
    description = "The Aws region"
    type = string
    default = "us-east-1"
}

variable "ami_id" {
    description = "Id de la AMI"
    type = string
    default = "ami-03131b864b200af53"
  
}

variable "tipo_instancia" {
    description = "Tipo de la instancia"
    type = string
    default = "t2.micro"
}

variable "nombre_llave" {
    description = "Nombre del par de llaves"
    type = string
    default = "mi-primera-llaves-rp"
}

variable "cantidad_instancias" {
    description = "Cantidad de instancias"
    type = number
    default = 3
}

variable "subnets_vpc" {
  description = "Subredes manuales de la VPC para los Mount Targets del EFS"
  type        = list(string)
  default = [
    "subnet-0687e855becf5a3c1", 
    "subnet-0b0116883c331cd51", 
    "subnet-09d6cd8e0863c8ac6", 
    "subnet-0c23f45217d931969", 
    "subnet-0932c2e6af6e84651"  
  ]
}
