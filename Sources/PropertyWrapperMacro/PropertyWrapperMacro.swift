

@attached(accessor, names: named(willSet))
public macro PropertyWrapperIgnored(_ ignoredWrapperNames: [String] = []) = #externalMacro(module: "PropertyWrapperMacroMacros", type: "PropertyWrapperIgnoredMacro")


@attached(memberAttribute)
public macro ApplyPropertyWrapper(_ propertyWrapperNames: [String] = []) = #externalMacro(module: "PropertyWrapperMacroMacros", type: "AddPropertyWrappersMacro")

