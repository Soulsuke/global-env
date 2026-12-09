#! /usr/bin/env zsh

case ${HOST} in
  chunchunmaru)
    # Workspace 1:
    cherrytree &
    vivaldi-stable &
    evolution &
    # Workspace 2:
    whatly &
    Telegram &
    discord &
  ;;

  unmei)
    # Workspace 1:
    cherrytree &
    vivaldi-stable &
    claws-mail &
    # Workspace 2:
    whatly &
    Telegram &
    # Workspace 10:
    steam &
  ;;

  *)
    notify-send "No common startup applications set."
  ;;
esac

