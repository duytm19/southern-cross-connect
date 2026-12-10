locals {
  common_tags = {
    Project     = "SouthernCrossConnect"
    Environment = var.env
    ManagedBy   = "terraform"
    Module      = "networking"
  }

  primary_public_subnets = [
    { az = "${var.aws_region}a", cidr = "10.0.1.0/24", name = "public-a" },
    { az = "${var.aws_region}b", cidr = "10.0.2.0/24", name = "public-b" },
    { az = "${var.aws_region}c", cidr = "10.0.3.0/24", name = "public-c" },
  ]

  primary_private_subnets = [
    { az = "${var.aws_region}a", cidr = "10.0.11.0/24", name = "private-compute-a" },
    { az = "${var.aws_region}b", cidr = "10.0.12.0/24", name = "private-compute-b" },
    { az = "${var.aws_region}c", cidr = "10.0.13.0/24", name = "private-compute-c" },
  ]

  primary_isolated_subnets = [
    { az = "${var.aws_region}a", cidr = "10.0.21.0/24", name = "isolated-data-a" },
    { az = "${var.aws_region}b", cidr = "10.0.22.0/24", name = "isolated-data-b" },
    { az = "${var.aws_region}c", cidr = "10.0.23.0/24", name = "isolated-data-c" },
  ]

  dr_public_subnets = [
    { az = "${var.dr_region}a", cidr = "10.1.1.0/24", name = "dr-public-a" },
    { az = "${var.dr_region}b", cidr = "10.1.2.0/24", name = "dr-public-b" },
  ]

  dr_private_subnets = [
    { az = "${var.dr_region}a", cidr = "10.1.11.0/24", name = "dr-private-compute-a" },
    { az = "${var.dr_region}b", cidr = "10.1.12.0/24", name = "dr-private-compute-b" },
  ]

  dr_isolated_subnets = [
    { az = "${var.dr_region}a", cidr = "10.1.21.0/24", name = "dr-isolated-data-a" },
    { az = "${var.dr_region}b", cidr = "10.1.22.0/24", name = "dr-isolated-data-b" },
  ]
}

# --- Primary VPC (ap-southeast-2, 3 AZs) ---

resource "aws_vpc" "primary" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = merge(local.common_tags, {
    Name = "southerncross-${var.env}-primary-vpc"
  })
}

resource "aws_default_security_group" "primary_default" {
  vpc_id = aws_vpc.primary.id

  tags = merge(local.common_tags, {
    Name = "southerncross-${var.env}-primary-default-locked"
  })
}

resource "aws_internet_gateway" "primary" {
  vpc_id = aws_vpc.primary.id

  tags = merge(local.common_tags, {
    Name = "southerncross-${var.env}-primary-igw"
  })
}

resource "aws_subnet" "primary_public" {
  count = length(local.primary_public_subnets)

  vpc_id                  = aws_vpc.primary.id
  availability_zone       = local.primary_public_subnets[count.index].az
  cidr_block              = local.primary_public_subnets[count.index].cidr
  map_public_ip_on_launch = false

  tags = merge(local.common_tags, {
    Name = "southerncross-${var.env}-${local.primary_public_subnets[count.index].name}"
    Tier = "public"
  })
}

resource "aws_subnet" "primary_private" {
  count = length(local.primary_private_subnets)

  vpc_id                  = aws_vpc.primary.id
  availability_zone       = local.primary_private_subnets[count.index].az
  cidr_block              = local.primary_private_subnets[count.index].cidr
  map_public_ip_on_launch = false

  tags = merge(local.common_tags, {
    Name = "southerncross-${var.env}-${local.primary_private_subnets[count.index].name}"
    Tier = "private_compute"
  })
}

resource "aws_subnet" "primary_isolated" {
  count = length(local.primary_isolated_subnets)

  vpc_id                  = aws_vpc.primary.id
  availability_zone       = local.primary_isolated_subnets[count.index].az
  cidr_block              = local.primary_isolated_subnets[count.index].cidr
  map_public_ip_on_launch = false

  tags = merge(local.common_tags, {
    Name = "southerncross-${var.env}-${local.primary_isolated_subnets[count.index].name}"
    Tier = "isolated_data"
  })
}

resource "aws_eip" "nat" {
  count  = var.nat_gateway_count
  domain = "vpc"

  tags = merge(local.common_tags, {
    Name = "southerncross-${var.env}-nat-eip-${count.index + 1}"
  })
}

resource "aws_nat_gateway" "primary" {
  count = var.nat_gateway_count

  allocation_id = aws_eip.nat[count.index].id
  subnet_id     = aws_subnet.primary_public[count.index].id

  tags = merge(local.common_tags, {
    Name = "southerncross-${var.env}-nat-gw-${count.index + 1}"
  })

  depends_on = [aws_internet_gateway.primary]
}

resource "aws_route_table" "primary_public" {
  vpc_id = aws_vpc.primary.id

  tags = merge(local.common_tags, {
    Name = "southerncross-${var.env}-primary-public-rt"
  })
}

resource "aws_route" "primary_public_igw" {
  route_table_id         = aws_route_table.primary_public.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.primary.id
}

resource "aws_route_table_association" "primary_public" {
  count = length(aws_subnet.primary_public)

  subnet_id      = aws_subnet.primary_public[count.index].id
  route_table_id = aws_route_table.primary_public.id
}

resource "aws_route_table" "primary_private" {
  count  = length(local.primary_private_subnets)
  vpc_id = aws_vpc.primary.id

  tags = merge(local.common_tags, {
    Name = "southerncross-${var.env}-primary-private-rt-${count.index + 1}"
  })
}

resource "aws_route" "primary_private_nat" {
  count = length(local.primary_private_subnets)

  route_table_id         = aws_route_table.primary_private[count.index].id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id         = aws_nat_gateway.primary[var.nat_gateway_count == 1 ? 0 : count.index].id
}

resource "aws_route_table_association" "primary_private" {
  count = length(aws_subnet.primary_private)

  subnet_id      = aws_subnet.primary_private[count.index].id
  route_table_id = aws_route_table.primary_private[count.index].id
}

resource "aws_route_table" "primary_isolated" {
  vpc_id = aws_vpc.primary.id

  tags = merge(local.common_tags, {
    Name = "southerncross-${var.env}-primary-isolated-rt"
  })
}

resource "aws_route_table_association" "primary_isolated" {
  count = length(aws_subnet.primary_isolated)

  subnet_id      = aws_subnet.primary_isolated[count.index].id
  route_table_id = aws_route_table.primary_isolated.id
}

# --- DR Warm-Standby VPC (ap-southeast-4, 2 AZs) ---

resource "aws_vpc" "dr" {
  region               = var.dr_region
  cidr_block           = "10.1.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = merge(local.common_tags, {
    Name = "southerncross-${var.env}-dr-vpc"
  })
}

resource "aws_default_security_group" "dr_default" {
  region = var.dr_region
  vpc_id = aws_vpc.dr.id

  tags = merge(local.common_tags, {
    Name = "southerncross-${var.env}-dr-default-locked"
  })
}

resource "aws_internet_gateway" "dr" {
  region = var.dr_region
  vpc_id = aws_vpc.dr.id

  tags = merge(local.common_tags, {
    Name = "southerncross-${var.env}-dr-igw"
  })
}

resource "aws_subnet" "dr_public" {
  count = length(local.dr_public_subnets)

  region                  = var.dr_region
  vpc_id                  = aws_vpc.dr.id
  availability_zone       = local.dr_public_subnets[count.index].az
  cidr_block              = local.dr_public_subnets[count.index].cidr
  map_public_ip_on_launch = false

  tags = merge(local.common_tags, {
    Name = "southerncross-${var.env}-${local.dr_public_subnets[count.index].name}"
    Tier = "public"
  })
}

resource "aws_subnet" "dr_private" {
  count = length(local.dr_private_subnets)

  region                  = var.dr_region
  vpc_id                  = aws_vpc.dr.id
  availability_zone       = local.dr_private_subnets[count.index].az
  cidr_block              = local.dr_private_subnets[count.index].cidr
  map_public_ip_on_launch = false

  tags = merge(local.common_tags, {
    Name = "southerncross-${var.env}-${local.dr_private_subnets[count.index].name}"
    Tier = "private_compute"
  })
}

resource "aws_subnet" "dr_isolated" {
  count = length(local.dr_isolated_subnets)

  region                  = var.dr_region
  vpc_id                  = aws_vpc.dr.id
  availability_zone       = local.dr_isolated_subnets[count.index].az
  cidr_block              = local.dr_isolated_subnets[count.index].cidr
  map_public_ip_on_launch = false

  tags = merge(local.common_tags, {
    Name = "southerncross-${var.env}-${local.dr_isolated_subnets[count.index].name}"
    Tier = "isolated_data"
  })
}

resource "aws_route_table" "dr_public" {
  region = var.dr_region
  vpc_id = aws_vpc.dr.id

  tags = merge(local.common_tags, {
    Name = "southerncross-${var.env}-dr-public-rt"
  })
}

resource "aws_route" "dr_public_igw" {
  region                 = var.dr_region
  route_table_id         = aws_route_table.dr_public.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.dr.id
}

resource "aws_route_table_association" "dr_public" {
  count = length(aws_subnet.dr_public)

  region         = var.dr_region
  subnet_id      = aws_subnet.dr_public[count.index].id
  route_table_id = aws_route_table.dr_public.id
}

resource "aws_route_table" "dr_private" {
  region = var.dr_region
  vpc_id = aws_vpc.dr.id

  tags = merge(local.common_tags, {
    Name = "southerncross-${var.env}-dr-private-rt"
  })
}

resource "aws_route_table_association" "dr_private" {
  count = length(aws_subnet.dr_private)

  region         = var.dr_region
  subnet_id      = aws_subnet.dr_private[count.index].id
  route_table_id = aws_route_table.dr_private.id
}

resource "aws_route_table" "dr_isolated" {
  region = var.dr_region
  vpc_id = aws_vpc.dr.id

  tags = merge(local.common_tags, {
    Name = "southerncross-${var.env}-dr-isolated-rt"
  })
}

resource "aws_route_table_association" "dr_isolated" {
  count = length(aws_subnet.dr_isolated)

  region         = var.dr_region
  subnet_id      = aws_subnet.dr_isolated[count.index].id
  route_table_id = aws_route_table.dr_isolated.id
}
