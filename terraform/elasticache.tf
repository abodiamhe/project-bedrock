resource "aws_elasticache_subnet_group" "cache" {
  name       = "bedrock-cache-subnets"
  subnet_ids = aws_subnet.private[*].id
}

resource "aws_security_group" "cache" {
  name        = "bedrock-cache-sg"
  description = "Redis access from inside the VPC"
  vpc_id      = aws_vpc.main.id

  ingress {
    description = "Redis from VPC"
    from_port   = 6379
    to_port     = 6379
    protocol    = "tcp"
    cidr_blocks = ["10.0.0.0/16"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "bedrock-cache-sg"
  }
}

resource "aws_elasticache_cluster" "redis" {
  cluster_id           = "bedrock-cart-redis"
  engine               = "redis"
  node_type            = "cache.t4g.micro"
  num_cache_nodes      = 1
  parameter_group_name = "default.redis7"
  subnet_group_name    = aws_elasticache_subnet_group.cache.name
  security_group_ids   = [aws_security_group.cache.id]

  # No transit_encryption_enabled (cart speaks plain Redis).
  # No port argument: the emulator picks a random port, and AWS defaults to 6379.
}