resource "aws_security_group" "management" {
  name   = "network-lab-management"
  vpc_id = aws_vpc.lab.id
}

resource "aws_security_group" "app" {
  name   = "network-lab-app"
  vpc_id = aws_vpc.lab.id
}

resource "aws_vpc_security_group_egress_rule" "management_to_app_ssh" {
  security_group_id            = aws_security_group.management.id
  referenced_security_group_id = aws_security_group.app.id
  ip_protocol                  = "tcp"
  from_port                    = 22
  to_port                      = 22
}

resource "aws_vpc_security_group_ingress_rule" "app_from_management_ssh" {
  security_group_id            = aws_security_group.app.id
  referenced_security_group_id = aws_security_group.management.id
  ip_protocol                  = "tcp"
  from_port                    = 22
  to_port                      = 22
}
