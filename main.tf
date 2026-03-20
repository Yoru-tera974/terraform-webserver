############################################
# 0) Réseau Docker pour connecter les conteneurs
############################################
resource "docker_network" "mynet" {
  name = "mynet"
}

############################################
# 1) Image Nginx
############################################
resource "docker_image" "nginx" {
  name = "nginx:latest"
}

############################################
# 2) Serveurs Web (principal + backup conditionnel)
############################################
resource "docker_container" "web" {
  count = var.enable_backup ? 2 : 1

  name  = "web-${count.index}"
  image = docker_image.nginx.name

  volumes {
    host_path      = abspath("${path.module}/html")
    container_path = "/usr/share/nginx/html"
  }

  ports {
    internal = 80
    external = 8080 + count.index
  }

  networks_advanced {
    name = docker_network.mynet.name
  }
}

############################################
# 3) Load Balancer Nginx (failover automatique)
############################################
resource "docker_container" "lb" {
  name  = "loadbalancer"
  image = "nginx:latest"

  ports {
    internal = 80
    external = 80
  }

  volumes {
    host_path      = abspath("${path.module}/lb.conf")
    container_path = "/etc/nginx/conf.d/default.conf"
  }

  networks_advanced {
    name = docker_network.mynet.name
  }

  depends_on = [
    docker_container.web
  ]
}