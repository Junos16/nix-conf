{ user, ... }:

{
  programs.git = {
    enable = true;

    settings = {
      user = {
        inherit (user.git) name email;
      };

      init.defaultBranch = "main";
    };
  };
}
