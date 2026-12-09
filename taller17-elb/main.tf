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

#Reglas SG instancias
#entrada ssh
resource "aws_vpc_security_group_ingress_rule" "http_ingress_ec2" {
  security_group_id            = aws_security_group.mi-sg-ec2.id
  referenced_security_group_id = aws_security_group.mi-sg-elb.id
  ip_protocol                  = "tcp"
  from_port                    = 80
  to_port                      = 80
}

// regla de entrada SSH opcional
resource "aws_vpc_security_group_egress_rule" "internet_egress_ec2" {
  security_group_id = aws_security_group.mi-sg-ec2.id
  ip_protocol       = "-1"
  cidr_ipv4         = "0.0.0.0/0"
}

resource "aws_vpc_security_group_ingress_rule" "http_ingress_elb" {
  security_group_id = aws_security_group.mi-sg-elb.id
  ip_protocol       = "tcp"
  from_port         = 80
  to_port           = 80
  cidr_ipv4         = "0.0.0.0/0"
}

resource "aws_vpc_security_group_egress_rule" "http_egress_elb" {
  security_group_id            = aws_security_group.mi-sg-elb.id
  referenced_security_group_id = aws_security_group.mi-sg-ec2.id
  ip_protocol                  = "tcp"
  from_port                    = 80
  to_port                      = 80
}

//Crear el security group ELB
//reglas de entrada, reglas de salida, security group instancias y elb
//crear las 3 instancias y asociar el security group de las instancias

resource "aws_instance" "mi_instancia_ec2" {
  ami                    = var.ami_id
  instance_type          = var.tipo_instancia
  key_name               = var.nombre_llave
  count                  = var.cantidad_instancias
  vpc_security_group_ids = [aws_security_group.mi-sg-ec2.id]
  user_data              = <<-EOF
#!/bin/bash

#Actualizar paquetes
dnf update -y
#Instalar apache
dnf install -y httpd
#inicializar y habilitar apache
systemctl enable --now httpd
#Declarar las variables
IP=$(hostname -I)
USUARIO=$(whoami)
HOSTNAME=$(hostname)
FECHA=$(date)
#Construir la pagina HTML

cat > /var/www/html/index.html <<EOF
<!DOCTYPE html>
<html lang="es">
<head>
<meta charset="UTF-8">
<title>Mi instancia Rensso Parra</title>
</head>
<body>
<h1>IP: $IP</h1>
<h1>Usuario: $USUARIO</h1>
<h1>Hostname: $HOSTNAME</h1>
<h1>Fecha: $FECHA</h1>
</body>
</html>
EOF

  tags = {
    Name = "Mi Instancia ELB - ${count.index + 1}"
  }
}

resource "aws_lb" "mi-alb" {
  name = "mi-alb-terraform-rp"
  //false: balanceador publico
  //true: balanceador interno/privado
  internal           = false
  load_balancer_type = "application"
  ip_address_type    = "ipv4"
  security_groups    = [aws_security_group.mi-sg-elb.id]
  subnets            = var.subnets_vpc
  tags = {
    name = "mi-alb-terraform"
  }
}

resource "aws_lb_target_group" "mi-target-group" {
  name             = "mi-target-group-terraform-rp"
  port             = "80" //protocolo con el que se comunica con las instancias
  protocol         = "HTTP"
  protocol_version = "HTTP1"
  target_type      = "instance"
  //vpc donde se encuentran las instancias ec2
  vpc_id = "vpc-0a049e01fc175aef0"
  //
  load_balancing_algorithm_type = "round_robin"
  //health_check
  health_check {
    enabled             = true
    protocol            = "HTTP"
    port                = 80
    path                = "/"
    interval            = 30
    timeout             = 5
    healthy_threshold   = 2
    unhealthy_threshold = 2
    matcher             = "200"
  }
  tags = {
    name = "mi-target-group-terraform"
  }
  //asociar las instacnais al target group
}

resource "aws_lb_target_group_attachment" "mi-target-group-attachment" {
  count = 3
  //identificador ARN del target group al que se asociaran las instancias EC2
  target_group_arn = aws_lb_target_group.mi-target-group.arn
  //identificador de la instancia EC2 que se asociara al target group
  target_id = aws_instance.mi_instancia_ec2[count.index].id
  //puerto al que esta escuchando las instancais, que debe ser el mismo que el target group
  port = 80
}

//creacion de listener del ALB
resource "aws_lb_listener" "mi-listener" {
  //identificador del ARN del ALB al que se asociara el listener
  load_balancer_arn = aws_lb.mi-alb.arn
  //puerto donde esta escuchando el listener
  port     = 80
  protocol = "HTTP"
  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.mi-target-group.arn
  }

}
