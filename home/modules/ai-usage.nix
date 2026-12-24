# AI Usage widget settings: local notification preferences; Codex stays off
# until a Codex login is configured in the widget's settings page.
{ ... }:
{
  home.file.".config/plasmoid-aiusage/config.yaml".text = ''
    notify: []
    notifyAuth: false
    codexEnabled: false
  '';
}
