# 1. Create a Custom VPC
resource "aws_vpc" "main_vpc" {
  cidr_block = "10.0.0.0/16"
  
  tags = {
    Name = "rds-monitoring-vpc"
  }
}

# 2. Create Subnet A (Zone us-east-1a)
resource "aws_subnet" "subnet_a" {
  vpc_id            = aws_vpc.main_vpc.id
  cidr_block        = "10.0.1.0/24"
  availability_zone = "us-east-1a"
}

# 3. Create Subnet B (Zone us-east-1b)
resource "aws_subnet" "subnet_b" {
  vpc_id            = aws_vpc.main_vpc.id
  cidr_block        = "10.0.2.0/24"
  availability_zone = "us-east-1b"
}

# 4. Create the DB Subnet Group
# This tells RDS: "You can use these two subnets"
resource "aws_db_subnet_group" "rds_subnet_group" {
  name       = "rds-alert-subnet-group"
  subnet_ids = [aws_subnet.subnet_a.id, aws_subnet.subnet_b.id]

  tags = {
    Name = "My DB subnet group"
  }
}