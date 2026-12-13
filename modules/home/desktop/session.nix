{
  internal.homeModules.desktop =
    { pkgs, ... }:
    {
      home.file.".face".source = ./_assets/profile.jpg;
      home.packages = [ pkgs.ffmpegthumbnailer ];
    };
}
