let
  mkWelcomeText = {
    name,
    description,
    path,
  }: {
    inherit path;

    description = name;

    welcomeText = ''
      # ${name}
      ${description}
    '';
  };
in {
  c = mkWelcomeText {
    path = ./c;
    name = "C Template";
    description = ''
      A simple C (CMake) example

      _Usage_:

      - `cmake -B build`

      - `cmake --build build`
    '';
  };
}
