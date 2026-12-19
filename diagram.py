from diagrams import Diagram, Cluster, Edge
from diagrams.aws.network import InternetGateway, NATGateway, ALB
from diagrams.aws.compute import EKS, EC2
from diagrams.aws.database import ElastiCache
from diagrams.aws.compute import ECR
from diagrams.aws.security import SecretsManager, IAMRole
from diagrams.onprem.ci import GithubActions
from diagrams.onprem.client import Users

with Diagram("Project Bedrock", filename="architecture", outformat="png", show=False, direction="LR"):
    users = Users("Internet users")
    gha = GithubActions("GitHub Actions")
    role = IAMRole("bedrock-github-actions\n(OIDC)")
    ecr = ECR("ECR\n11 repositories")
    sm = SecretsManager("Secrets Manager\ncart-redis")

    gha >> Edge(label="OIDC") >> role
    role >> ecr

    with Cluster("VPC 10.0.0.0/16 (project-bedrock-vpc)"):
        igw = InternetGateway("Internet gateway")
        with Cluster("us-east-1a"):
            with Cluster("Public subnet"):
                nat = NATGateway("NAT gateway")
                alb = ALB("ALB")
            with Cluster("Private subnet A"):
                nodes_a = EC2("bedrock-nodes")
        with Cluster("us-east-1b"):
            with Cluster("Public subnet "):
                pub_b = InternetGateway("(public)")
            with Cluster("Private subnet B"):
                nodes_b = EC2("bedrock-nodes")
        eks = EKS("project-bedrock-cluster\nEKS 1.37")
        redis = ElastiCache("ElastiCache\nbedrock-cart-redis")

        users >> igw >> alb >> eks
        eks >> nodes_a
        eks >> nodes_b
        nodes_a >> redis
        nodes_b >> redis
        nodes_a >> nat

    role >> eks
    ecr >> Edge(style="dashed", label="pull images") >> nodes_a
    sm >> Edge(style="dashed", label="redis endpoint") >> eks