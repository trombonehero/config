function cat
  if which bat > /dev/null
    bat --paging=never $argv
  else if which batcat > /dev/null
    batcat --style=plain $argv
  else
    /bin/cat $argv
  end
end
