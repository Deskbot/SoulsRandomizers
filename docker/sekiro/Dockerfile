# Build environment for the Sekiro randomizer, so that nothing needs installing on the host.
# Use docker/sekiro/build.sh rather than running this directly.

# The .NET 8 SDK can still build the net6.0 projects; it downloads the 6.0 targeting packs from NuGet.
FROM mcr.microsoft.com/dotnet/sdk:8.0

# The project files reference these source dependencies by relative path (../../SoulsIds etc.),
# so they are cloned as siblings of where SoulsRandomizers is placed at build time (/src).
# Pass a branch, tag or commit to pin one; by default the upstream default branch is used.
ARG SOULSIDS_REF=
ARG SOULSFORMATS_REF=
ARG TABCONTROL_REF=

WORKDIR /src
RUN set -eu; \
    clone() { \
        git clone --quiet "https://github.com/thefifthmatt/$1" "$1"; \
        if [ -n "$2" ]; then git -C "$1" checkout --quiet "$2"; fi; \
        echo "$1 at $(git -C "$1" rev-parse --short HEAD)"; \
    }; \
    clone SoulsIds "$SOULSIDS_REF"; \
    clone SoulsFormatsNEXT "$SOULSFORMATS_REF"; \
    clone yet-another-tab-control "$TABCONTROL_REF"

# The public yet-another-tab-control lags behind the copy RandomizerCommon.WinForms was written against:
# EldenForm uses YaTabPage.TabForeColor, which it lacks. Only the Elden Ring form uses it (to grey out
# tab labels), so a plain property is enough for the Sekiro app to compile. Fails loudly if the file changes.
RUN set -eu; \
    f=/src/yet-another-tab-control/UI/Controls/YaTabPage.cs; \
    if ! grep -q TabForeColor "$f"; then \
        grep -q 'public bool Blink { get; set; }' "$f"; \
        sed -i 's|public bool Blink { get; set; }|&\n\t\tpublic System.Drawing.Color TabForeColor { get; set; } = System.Drawing.SystemColors.ControlText;|' "$f"; \
    fi

COPY Directory.Build.props /src/Directory.Build.props
COPY build-in-container.sh /usr/local/bin/build-in-container.sh
RUN chmod +x /usr/local/bin/build-in-container.sh

ENTRYPOINT ["/usr/local/bin/build-in-container.sh"]
