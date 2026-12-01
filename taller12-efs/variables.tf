#Region donde se desplegarán los recursos
variable "region" {
    description = "The Aws region"
    type = string
    default = "us-east-1"
}

variable "ami_id" {
    description = "Id de la AMI"
    type = string
    default = "ami-00f43ee0e98d52529"
  
}

variable "tipo_instancioa" {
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
    default = 2
}

variable "subnets_efs" {
  description = "Subredes manuales de la VPC para los Mount Targets del EFS"
  type        = list(string)
  default = [
    "subnet-0687e855becf5a3c1", # us-east-1a
    "subnet-0b0116883c331cd51", # us-east-1b
    "subnet-09d6cd8e0863c8ac6", # us-east-1c
    "subnet-0c23f45217d931969", # us-east-1d
    "subnet-0932c2e6af6e84651"  # us-east-1f
  ]
}