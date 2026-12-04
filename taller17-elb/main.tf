provider "aws" {
  region = "us-east-1"

}

//crear el security group EC2
resource "aws_security_group" "mi-sg-ec2" {
  name        = "mi-security-group-instancias"
  description = "Security group para mi instancia de ELB"
  vpc_id      = "vpc-0a049e01fc175aef0"

}

resource "aws_security_group" "mi-sg-elb" {
    name        = "mi-security-group-ELB"
  description = "Security group para mi instancia de Terraform"
  vpc_id      = "vpc-0a049e01fc175aef0"


}


//Crear el security group ELB
//reglas de entrada, reglas de salida, security group instancias y elb
//crear las 3 instancias y asociar el security group de las instancias
