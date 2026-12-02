{
  description = "Curriculum Vitae (Typst / Nix)";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-parts.url = "github:hercules-ci/flake-parts";
    systems.url = "github:nix-systems/default";
    cv-data = {
      url = "github:o-thiago/cv-data";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        flake-parts.follows = "flake-parts";
        systems.follows = "systems";
      };
    };
  };

  outputs =
    inputs@{ flake-parts, systems, ... }:
    flake-parts.lib.mkFlake { inherit inputs; } {
      systems = import systems;
      perSystem =
        { pkgs, ... }:
        let
          cvExamplePdf = pkgs.stdenv.mkDerivation {
            pname = "curriculum-vitae-example";
            version = "2.0.0";
            src = ./.;

            nativeBuildInputs = [ pkgs.typst ];

            buildPhase = ''
              mkdir -p data
              cp -f ${inputs.cv-data}/cv.example.yaml data/cv.yaml
              typst compile --root . resumes/en/resume.typ resume.pdf
              typst compile --root . resumes/pt-br/curriculo.typ curriculo.pdf
            '';

            installPhase = ''
              mkdir -p $out/resumes/en $out/resumes/pt-br
              cp resume.pdf $out/
              cp resume.pdf $out/resumes/en/
              cp curriculo.pdf $out/
              cp curriculo.pdf $out/resumes/pt-br/
            '';
          };

          buildLocalScript = pkgs.writeShellApplication {
            name = "build-local-cvs";
            runtimeInputs = [ pkgs.typst ];
            text = ''
              CV_DATA_DIR="''${1:-../cv-data}"
              OUT_DIR="output"
              mkdir -p data "$OUT_DIR"

              build_one() {
                local yaml_file="$1"
                local name="$2"
                mkdir -p "$OUT_DIR/$name"
                cp -f "$yaml_file" data/cv.yaml
                typst compile --root . resumes/en/resume.typ "$OUT_DIR/$name/resume.pdf"
                typst compile --root . resumes/pt-br/curriculo.typ "$OUT_DIR/$name/curriculo.pdf"
                echo "Built $OUT_DIR/$name/{resume,curriculo}.pdf"
              }

              if [ -f "$CV_DATA_DIR/cv.yaml" ]; then
                build_one "$CV_DATA_DIR/cv.yaml" "full"
              fi

              if [ -d "$CV_DATA_DIR/roles" ]; then
                shopt -s nullglob
                for role_file in "$CV_DATA_DIR"/roles/*.yaml "$CV_DATA_DIR"/roles/*.yml; do
                  role_name="$(basename "$role_file")"
                  role_name="''${role_name%.*}"
                  build_one "$role_file" "$role_name"
                done
              fi
            '';
          };
        in
        {
          packages = {
            default = cvExamplePdf;
            cv = cvExamplePdf;
            build-local = buildLocalScript;
          };

          apps.default = {
            type = "app";
            program = "${buildLocalScript}/bin/build-local-cvs";
          };

          devShells.default = pkgs.mkShell {
            packages = with pkgs; [
              typst
              typstyle
              tinymist
              buildLocalScript
            ];
          };
        };
    };
}
