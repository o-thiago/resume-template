{
  description = "Curriculum Vitae (Typst / Nix)";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-parts.url = "github:hercules-ci/flake-parts";
    systems.url = "github:nix-systems/default";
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
              typst compile --root . --input example=true resumes/en/resume.typ resume.pdf
              typst compile --root . --input example=true resumes/pt-br/curriculo.typ curriculo.pdf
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
              if [ -f ".env" ]; then
                set -a
                # shellcheck disable=SC1091
                source .env
                set +a
              fi

              env_args=()
              for pair in \
                "name:''${CV_NAME:-}" \
                "handle:''${CV_HANDLE:-}" \
                "location:''${CV_LOCATION:-}" \
                "phone:''${CV_PHONE:-}" \
                "email:''${CV_EMAIL:-}" \
                "linkedin:''${CV_LINKEDIN:-}" \
                "github:''${CV_GITHUB:-}" \
                "site_url:''${CV_SITE_URL:-}"
              do
                key="''${pair%%:*}"
                val="''${pair#*:}"
                if [ -n "$val" ]; then
                  env_args+=(--input "$key=$val")
                fi
              done

              OUT_DIR="output"
              mkdir -p "$OUT_DIR"

              build_one() {
                local rel_data_path="$1"
                local name="$2"
                mkdir -p "$OUT_DIR/$name"
                typst compile --root . --input "data=../../$rel_data_path" "''${env_args[@]}" resumes/en/resume.typ "$OUT_DIR/$name/resume.pdf"
                typst compile --root . --input "data=../../$rel_data_path" "''${env_args[@]}" resumes/pt-br/curriculo.typ "$OUT_DIR/$name/curriculo.pdf"
                echo "Built $OUT_DIR/$name/{resume,curriculo}.pdf"
              }

              if [ -f "data/cv.yaml" ]; then
                build_one "data/cv.yaml" "full"
              fi

              if [ -d "data/roles" ]; then
                shopt -s nullglob
                for role_file in data/roles/*.yaml data/roles/*.yml; do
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
