@0xb7d1f3a25c8e4961;

using Spk = import "/sandstorm/package.capnp";

const pkgdef :Spk.PackageDefinition = (
  id = "2rz8ffe54hdcywndwdqtda46rgn9nvt0rvje4jmxj7cj21vtjvm0",

  manifest = (
    appTitle = (defaultText = "Palette Check"),
    appVersion = 1,
    appMarketingVersion = (defaultText = "1.0.0"),

    actions = [
      ( nounPhrase = (defaultText = "palette"),
        command = .command
      )
    ],
    continueCommand = .command,

    metadata = (
      icons = (
        appGrid = (svg = embed "market/icon.svg"),
        grain = (svg = embed "market/icon.svg"),
        market = (svg = embed "market/icon.svg"),
        marketBig = (svg = embed "market/icon.svg")
      ),
      website = "https://arteontools.com/colours/palettes-contrast/color-contrast-checker",
      codeUrl = "https://github.com/OskarWiktor/arteontools/tree/main/sandstorm-palette-check",
      license = (
        openSource = mit,
        notices = (defaultText = embed "dist/go-license.txt")
      ),
      categories = [graphics, developerTools],
      author = (contactEmail = "contact@arteontools.com"),
      description = (defaultText = embed "market/description.md"),
      shortDescription = (defaultText = "Color palette checker"),
      screenshots = [
        (width = 1240, height = 860, png = embed "market/screenshot-1.png"),
        (width = 1240, height = 860, png = embed "market/screenshot-2.png")
      ],
      changeLog = (defaultText = embed "market/changelog.md")
    )
  ),

  sourceMap = (searchPath = [(sourcePath = "dist/root")]),
  alwaysInclude = ["."],

  bridgeConfig = (
    viewInfo = (
      permissions = [
        ( name = "edit",
          title = (defaultText = "edit"),
          description = (defaultText = "allows adding, changing and removing colors")
        )
      ],
      roles = [
        ( title = (defaultText = "editor"),
          permissions = [true],
          verbPhrase = (defaultText = "can edit"),
          default = true
        ),
        ( title = (defaultText = "viewer"),
          permissions = [false],
          verbPhrase = (defaultText = "can view")
        )
      ]
    )
  )
);

const command :Spk.Manifest.Command = (
  argv = ["/sandstorm-http-bridge", "8000", "--", "/palette-check"],
  environ = [(key = "PATH", value = "/usr/bin:/bin")]
);
