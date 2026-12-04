# shellcheck shell=bash
#
# From the bash manual page: For almost every purpose
# aliases are superseded by shell functions.

## See the Bash-Builtins like "alias" and "declare" at:
## https://www.gnu.org/software/bash/manual/bash.html#Bash-Builtins

# In order to avoid a function calls itself, you can specify
# to execute the original command. Example: to call the 'clear'
# command inside a function "clear", you need to use:
#   command clear;

# Solves the bug https://github.com/flathub/org.gnome.Evince/issues/33
flatpakClearFontsCache() {
    flatpak run --command=fc-cache org.gnome.Evince -f -v
}
export -f flatpakClearFontsCache

# Display all the apps and the bounded runtime on the remote repository
# Usage: flatpakListAllRemoteApp
flatpakListAllRemoteApp() {
    flatpak remote-ls flathub --app --columns=application,runtime
}
export -f flatpakListAllRemoteApp

# Display all the installed apps
# Usage: flatpakListAllInstalledApp
# Usage: flatpakListAllInstalledApp "application,runtime,..."
# Usage: flatpakListAllInstalledApp "application,runtime,..." "org.gnome.Platform/x86_64/45 org.gnome.Platform/x86_64/46"
flatpakListAllInstalledApp() {
    defaultFields="application,version,size,runtime"
    defaultRuntimes="${FLATPAK_RUNTIME_KDE[@]} ${FLATPAK_RUNTIME_GNOME[@]} ${FLATPAK_RUNTIME_FREEDESKTOP[@]}"

    # $1 if not empty, default value if $1 is empty or unset
    fields=${1:-$defaultFields}
    rts=${2:-$defaultRuntimes}

    local -a runtimes=()
    if [ -n "${2:-}" ]; then
        IFS=' ' read -r -a runtimes <<< "$rts"
    fi

    if [ ${#runtimes[@]} -gt 0 ]; then
        for runtime in "${runtimes[@]}"; do
            flatpak list --app --columns="$fields" --app-runtime="$runtime" | tail -n +1
        done
    else
        flatpak list --app --columns="$fields" | cat
    fi
}

# Display all the installed apps ID
# Usage: flatpakListAllInstalledAppId
# Usage: flatpakListAllInstalledAppId "org.gnome.Platform/x86_64/45 org.gnome.Platform/x86_64/46"
flatpakListAllInstalledAppId() {
    flatpakListAllInstalledApp "application" "${1:-}"
}
export -f flatpakListAllInstalledAppId

# Display all the installed apps ID
# Usage: flatpakListAllInstalledAppId
flatpakListAllInstalledAppIdAndCommit() {
  appsRef=$(flatpakListAllInstalledApp "ref" 2>/dev/null)
  while IFS= read -r ref; do
    # Recupera commit hash (se disponibile) e nome app
    commit=$(flatpak info --show-commit "$ref" 2>/dev/null || echo "sconosciuto")
    printf "%-60s  %s\n" "$commit" "$ref"
  done <<< "$appsRef"
}
export -f flatpakListAllInstalledAppIdAndCommit

# Display all the installed runtimes
# Usage: flatpakListAllInstalledRuntimes [remoteRegex]
flatpakListAllInstalledRuntimes() {
    while read -r ref branch installation size version; do
        printf "%-55s %-12s %-12s %-10s %-12s \n" "$ref" "$branch" "$installation" "$size" "$version"
    done < <(flatpak list --runtime --all --columns=ref,branch,installation,size,version | grep --invert-match ".Locale" | grep "$*")
}
export -f flatpakListAllInstalledRuntimes

# Display only the installed apps and the bounded runtimes
# Usage: flatpakFilterRemoteRuntimeOfInstalledApps
flatpakFilterRemoteRuntimeOfInstalledApps() {
    # Creo la MAPPA di voci (app -> runtime) dal repository remoto
    declare -A remoteAppArray
    while read -r appId runtime; do
        declare -A remoteAppArray+="([$appId]=$runtime)"
    done < <(flatpakListAllRemoteApp)

    # Creo la MAPPA di voci (app -> runtime) dal repository locale
    declare -A installedAppArray
    while read -r appId runtime; do
        declare -A installedAppArray+="([$appId]=$runtime)"
    done < <(flatpakListAllInstalledApp "application,runtime")

    # Stampo le informazioni "appId runtimeLocale runtimeRemoto"
    for appId in "${!installedAppArray[@]}"; do
        printf "%-40s %-40s %-40s \n" "$appId" "${installedAppArray["$appId"]}" "${remoteAppArray["$appId"]}"
    done
}
export -f flatpakFilterRemoteRuntimeOfInstalledApps

# Show updatable apps that use a runtime in the list (passed as parameter)
# Usage: flatpakFilterUpdatableApps
# Usage: flatpakFilterUpdatableApps 'org.gnome.Platform/x86_64/40' 'org.gnome.Platform/x86_64/41' ...
flatpakFilterUpdatableApps() {
    if [ "$#" -eq 0  ]; then
      echo "Nessun runtime specificato" >&2
      return 1
    fi

    local installedApp
    installedApp="$(flatpakFilterRemoteRuntimeOfInstalledApps)"

    # Leggo le informazioni sul runtime corrente e remoto di ogni app
    updatableAppIdArray=()

    while read -r appId _usedRuntime remoteRuntime; do
      for runtime in "$@"; do
        if [[ "$remoteRuntime" == "$runtime" ]]; then
          # TO DEBUG printf "%-40s %-40s %-40s %-4s \n\n" "$appId" "$_usedRuntime" "$remoteRuntime" "EQUALS"
          updatableAppIdArray+=("$appId")
          break
        fi
      done
    done <<< "$installedApp"

    for appId in "${updatableAppIdArray[@]}"
    do
      printf "%s\n" "$appId"
    done
}
export -f flatpakFilterUpdatableApps

# Update only the apps bounded to the specified runtime
# If an App are stuck on a previous runtime (x86_64/22.08), it doesn't update it

# Usage: flatpakUpdateAppBasedOnCurrentRuntimeFreedesktop [--assumeyes]
flatpakUpdateAppBasedOnCurrentRuntimeFreedesktop() {
    # var FLATPAK_RUNTIME_FREEDESKTOP defined in file my_env.conf
    app="$(flatpakFilterUpdatableApps "${FLATPAK_RUNTIME_FREEDESKTOP[@]}")"
    if [ -z "$app"  ]; then
      echo "Nessuna applicazione da aggiornare." >&2
      return 1
    fi
    mapfile -t apps <<< "$app" # converte in array
    flatpak update "$@" "${apps[@]}"
}
export -f flatpakUpdateAppBasedOnCurrentRuntimeFreedesktop

# Usage: flatpakUpdateAppBasedOnCurrentRuntimeGnome [--assumeyes]
flatpakUpdateAppBasedOnCurrentRuntimeGnome() {
    # var FLATPAK_RUNTIME_GNOME defined in file my_env.conf
    app="$(flatpakFilterUpdatableApps "${FLATPAK_RUNTIME_GNOME[@]}")"
    if [ -z "$app"  ]; then
      echo "Nessuna applicazione da aggiornare." >&2
      return 1
    fi
    mapfile -t apps <<< "$app" # converte in array
    flatpak update "$@" "${apps[@]}"
}
export -f flatpakUpdateAppBasedOnCurrentRuntimeGnome

# Usage: flatpakUpdateAppBasedOnCurrentRuntimeKde [--assumeyes]
flatpakUpdateAppBasedOnCurrentRuntimeKde() {
    # var FLATPAK_RUNTIME_KDE defined in file my_env.conf
    app="$(flatpakFilterUpdatableApps "${FLATPAK_RUNTIME_KDE[@]}")"
    if [ -z "$app"  ]; then
      echo "Nessuna applicazione da aggiornare." >&2
      return 1
    fi
    mapfile -t apps <<< "$app" # converte in array
    flatpak update "$@" "${apps[@]}"
}
export -f flatpakUpdateAppBasedOnCurrentRuntimeKde

# Usage: flatpakUpdateAppBasedOnCurrentRuntimeAll [--assumeyes]
flatpakUpdateAppBasedOnCurrentRuntimeAll() {
  flatpakUpdateAppBasedOnCurrentRuntimeKde "$@"
  flatpakUpdateAppBasedOnCurrentRuntimeGnome "$@"
  flatpakUpdateAppBasedOnCurrentRuntimeFreedesktop "$@"
}
export -f flatpakUpdateAppBasedOnCurrentRuntimeAll

# Usage: flatpakShowRemoteCommitOfApp org.app
flatpakShowRemoteCommitOfApp() {
  flatpak remote-info --log flathub "$@"
}
export -f flatpakShowRemoteCommitOfApp

# converts all Excels files to CSV files
# Usage: convertAllXslxToCsv
convertAllXslxToCsv() {

  # nullglob: if there is no file, don't output anything
  # nocaseglob: will match *.wav, *.Wav, *.WaV etc
  shopt -s nullglob nocaseglob

  for file in *.xlsx
  do
    flatpak run org.libreoffice.LibreOffice --headless --convert-to csv --outdir . "${file}";
  done
}
export -f convertAllXslxToCsv

# converts all CSV files to Excel files
# Usage: convertAllCsvToXslx
convertAllCsvToXslx() {

  # nullglob: if there is no file, don't output anything
  # nocaseglob: will match *.wav, *.Wav, *.WaV etc
  shopt -s nullglob nocaseglob

  for file in *.csv
  do
    flatpak run org.libreoffice.LibreOffice --headless  --convert-to xlsx --outdir . "${file}";
  done
}
export -f convertAllCsvToXslx

## play a video and exit
flatpakVlcPlayAndExit() {
  flatpak run org.videolan.VLC --play-and-exit "$@"
}
export -f flatpakVlcPlayAndExit
