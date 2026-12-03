input:
let
  ids =
    builtins.filter (t: builtins.isString t && t != "")
      (builtins.split "[[:space:]]+" input);
  counts = builtins.mapAttrs (_: builtins.length) (builtins.groupBy (t: t) ids);
  byCount = builtins.sort (a: b: counts.${a} < counts.${b}) (builtins.attrNames counts);
  bottom3 = builtins.genList (i: builtins.elemAt byCount i) 3;
in
builtins.foldl' builtins.mul 1 (map builtins.fromJSON bottom3)
