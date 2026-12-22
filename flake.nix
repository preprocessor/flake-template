{
  description = "A simple but flexible flake template for my personal use.";

  outputs = { self }: {
    templates.default = {
      path = ./template;
      description = "A basic flake with a perSystem helper function";
    };
  };
}
