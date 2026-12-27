zinit snippet OMZ::lib/git.zsh
for plugin in git colorize docker-compose golang archlinux colored-man-pages fancy-ctrl-z jsontools rand-quote; do
  zinit snippet "OMZ::plugins/$plugin/$plugin.plugin.zsh"
done
unset plugin
zinit light zsh-users/zsh-autosuggestions
zinit light zdharma-continuum/history-search-multi-word
