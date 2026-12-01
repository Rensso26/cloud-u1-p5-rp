provider "aws" {
  region = var.region #region donde se desplegaran los recursos
}

resource "aws_security_group" "mi-sg-terraform-efs-instancias-14" {
  name        = "mi-security-group-instancias-efs"
  description = "Security group para mi instancia de Terraform"
  vpc_id      = "vpc-0a049e01fc175aef0"

}

resource "aws_security_group" "mi-sg-efs-14" {
  name        = "mi-security-group-efs"
  description = "Security group para mi efs de Terraform"
  vpc_id      = "vpc-0a049e01fc175aef0"

}

#Reglas SG instancias
#entrada ssh
resource "aws_vpc_security_group_ingress_rule" "ingress_ssh_instancias" {
  security_group_id = aws_security_group.mi-sg-terraform-efs-instancias-14.id
  ip_protocol = "tcp"
  from_port = 22
  to_port = 22
  cidr_ipv4 = "0.0.0.0/0"
  
}

#Salida
#Salida a EFS 2049
resource "aws_vpc_security_group_egress_rule" "egress_efs_instancias" {
  security_group_id = aws_security_group.mi-sg-terraform-efs-instancias-14.id
  ip_protocol = "tcp"
  from_port = 2049
  to_port = 2049
  #Destino
  referenced_security_group_id = aws_security_group.mi-sg-efs-14.id
  
}
#Salida a Internet all traffic

resource "aws_vpc_security_group_egress_rule" "egress_ethernet" {
  security_group_id = aws_security_group.mi-sg-terraform-efs-instancias-14.id
  ip_protocol = "-1"
  #Destino
  cidr_ipv4 = "0.0.0.0/0"
}

#Reglas SG EFS
#Entrada
#Regla entrafa EFS 2049
resource "aws_vpc_security_group_ingress_rule" "ingress_efs" {
  security_group_id = aws_security_group.mi-sg-efs-14.id
  ip_protocol = "tcp"
  from_port = "2049"
  to_port = "2049"
  #Origen
  referenced_security_group_id = aws_security_group.mi-sg-terraform-efs-instancias-14.id
}


#Salida
##No se requiere Reglas de salida

 resource "aws_instance" "mi_instancia_efs" {
   ami                    = var.ami_id
   instance_type          = var.tipo_instancioa #tipo de instancia
   key_name               = var.nombre_llave
   count                  = var.cantidad_instancias
   vpc_security_group_ids = [aws_security_group.mi-sg-terraform-efs-instancias-14.id]
   tags = {
     Name = "Mi Instancia EFS - ${count.index + 1}"
   }

 }

resource "aws_efs_file_system" "mi_efs" {
  creation_token = "mi-efs-terraform-rp"
  encrypted      = true

  tags = {
    Name = "mi-efs-terraform-rp"
  }
}

resource "aws_efs_mount_target" "mi_efs_mounts" {
  count           = length(var.subnets_efs)
  file_system_id  = aws_efs_file_system.mi_efs.id
  subnet_id       = var.subnets_efs[count.index]
  security_groups = [aws_security_group.mi-sg-efs-14.id]
}

