{
  flake.nixosModules.glances =
    { config, ... }:
    {
      assertions = [
        {
          assertion = config.virtualisation.docker.enable;
          message = "glances requires the docker daemon (enable mactoflake.containers with rootless = false).";
        }
      ];

      # Pin Glances v4 via OCI container because nixpkgs ships Glances 5.x,
      # which removed /api/4 (breaking both Home Assistant and Homepage) and
      # omits the Python `docker` plugin dependency.
      virtualisation.oci-containers = {
        backend = "docker";
        containers.glances = {
          image = "nicolargo/glances:4.5.11-full";
          autoStart = true;
          extraOptions = [
            "--network=host"
            "--pid=host"
          ];
          environment = {
            GLANCES_OPT = "-w -B 0.0.0.0 -p 61208";
          };
          volumes = [
            "/var/run/docker.sock:/var/run/docker.sock:ro"
            "/etc/os-release:/etc/os-release:ro"
          ];
        };
      };
    };
}
