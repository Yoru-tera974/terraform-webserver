resource "docker_image" "nginx" {
  name = "nginx:latest"
}

resource "docker_container" "webserver" {
  name  = "vm-web"
  image = docker_image.nginx.image_id

  ports {
    internal = 80
    external = 8080
  }

  volumes {
    host_path      = "C:/Users/evan/Documents/tp1/html"
    container_path = "/usr/share/nginx/html"
  }

  command = [
    "nginx",
    "-g",
    "daemon off;"
  ]
}