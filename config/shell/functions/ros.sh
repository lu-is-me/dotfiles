# Shared by bash and zsh. Usage: go_ros [distro]
go_ros() {
  local sh d="${1:-$ROS_DISTRO}" found="" n=0 p underlay=""

  if [ -n "$ZSH_VERSION" ]; then
    sh=zsh
    setopt local_options null_glob
  elif [ -n "$BASH_VERSION" ]; then
    sh=bash
  else
    echo "go_ros: need bash or zsh" >&2; return 1
  fi

  if [ -n "$AMENT_PREFIX_PATH" ]; then
    echo "go_ros: ROS ($ROS_DISTRO) already sourced in this shell; open a new one to switch." >&2
    return 1
  fi

  # Auto-detect installed distros if none given
  if [ -z "$d" ]; then

    for p in /opt/ros/*/setup."$sh" /usr/lib64/ros-*/setup."$sh"; do
      [ -f "$p" ] || continue
      p=${p%/setup.*}
      p=${p##*/}
      p=${p#ros-}
      case " $found " in *" $p "*) continue ;; esac # already listed (e.g. symlink)
      found="$found $p"
      n=$((n + 1))
    done

    case $n in
    0)
      echo "go_ros: no ROS 2 installation found" >&2; return 1
      ;;
    1) d=${found# } ;;
    *)
      printf 'Installed distros:%s\nWhich one? ' "$found"
      read -r d
      ;;
    esac
  fi

  case "$d" in
  '' | *[!a-z]*)
    echo "go_ros: invalid distro '$d'" >&2; return 1
    ;;
  esac

  # Underlay: first match wins
  for p in "/opt/ros/$d" "/usr/lib64/ros-$d"; do
    [ -f "$p/setup.$sh" ] && {
      underlay=$p; break
    }
  done
  [ -n "$underlay" ] || {
    echo "go_ros: no setup.$sh for '$d'" >&2; return 1
  }

  . "$underlay/setup.$sh"
  echo "📦 $d from $underlay"

  # Optional overlay from the current directory
  if [ -f "./install/local_setup.$sh" ]; then
    . "./install/local_setup.$sh"
    echo "🧩 overlay: $PWD/install"
  fi

  # colcon completion only if ros2's own hook didn't cover it
  if command -v register-python-argcomplete >/dev/null 2>&1 && command -v colcon >/dev/null 2>&1; then
    eval "$(register-python-argcomplete --shell "$sh" colcon)"
  fi

  printf '\n%s | %s | RMW: %s | ROS: %s\n🤖 Welcome to ROS on %s\n\n' \
    "$(uname -sr)" "$(python3 -V 2>&1)" "${RMW_IMPLEMENTATION:-default}" \
    "$ROS_DISTRO" "$(hostname)"
}
