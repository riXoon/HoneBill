resource "aws_vpc" "honebill_vpc" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = { Name = "${var.project_name}-vpc" }
}

resource "aws_internet_gateway" "honebill_igw" {
  vpc_id = aws_vpc.honebill_vpc.id
  tags   = { Name = "${var.project_name}-igw" }
}

resource "aws_subnet" "public_subnet" {
  vpc_id                  = aws_vpc.honebill_vpc.id
  cidr_block              = "10.0.1.0/24"
  availability_zone       = var.az
  map_public_ip_on_launch = true

  tags = { Name = "${var.project_name}-public-1a" }
}

resource "aws_subnet" "private_subnet" {
  vpc_id            = aws_vpc.honebill_vpc.id
  cidr_block        = "10.0.11.0/24"
  availability_zone = var.az

  tags = { Name = "${var.project_name}-private-1a" }
}

resource "aws_route_table" "public_rt" {
  vpc_id = aws_vpc.honebill_vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.honebill_igw.id
  }

  tags = { Name = "${var.project_name}.${var.environment}-public-rt" }
}

resource "aws_route_table_association" "public_assoc" {
  subnet_id      = aws_subnet.public_subnet.id
  route_table_id = aws_route_table.public_rt.id
}