# generating key pair
resource "aws_key_pair" "mykey"{
    key_name= "terra-key"
    public_key= file("C:/Users/amitk/Documents/New Web Dev/Terraform/terra-key.pub")
}

# default vpc
 
resource "aws_default_vpc" "default"{

}



# creating security group
resource "aws_security_group" "my-sg"{
    name= "terra-sg"
    description= "security group for terraform practice"
    vpc_id=aws_default_vpc.default.id

    ingress{
        from_port=22
        to_port=22
        protocol="tcp"
        cidr_blocks=["0.0.0.0/0"]
        description="anywhere ssh access"
    }

    ingress{
        from_port=80
        to_port=80
        protocol="tcp"
        cidr_blocks=["0.0.0.0/0"]
        description="anywhere http access"  

    }

    egress{
        from_port=0
        to_port=0
        protocol="-1"
        cidr_blocks=["0.0.0.0/0"]
        description="allow all outbound traffic"
}
}

# creating ec2 instance

resource "aws_instance" "my-ec2"{
    for_each=tomap({
        "automate-micro"="t2.micro"
    })
    ami=var.ec2_ami_id
    instance_type=each.value
    key_name=aws_key_pair.mykey.key_name
    security_groups = [aws_security_group.my-sg.name]
    user_data = file("C:/Users/amitk/Documents/New Web Dev/Terraform/nginx.sh")
    root_block_device {
      volume_size = var.ec2_root_storage_size
      volume_type = "gp3"
    }

    tags = {
        Name=each.key
    }
}
