# Swift: Property Wrapper Macro

This repository contains the following two macros.
1. A Macro for applying a list of property wrappers to members within a class
2. A macro to be attached to individual members to specify which property wrapper should be ignored.


For more details on Macros, please refer to my article [Swift Macros From 0 to Hero*0.01!](https://levelup.gitconnected.com/swift-macros-from-0-to-hero-0-01-2ff3eac8571a)


For more details on property wrapper, please refer to my blog [Swift Property Wrapper From Basic To Advance](https://medium.com/@itsuki.enjoy/swift-property-wrapper-from-basic-to-advance-66830f6024b0)


For the basics implementation of property wrappers as well as wrapper composition (chaining), please check out another of my repository [Swift_PropertyWrapperDemo](https://github.com/0Itsuki0/Swift_PropertyWrapperDemo)



## Basic Usage
```swift

@ApplyPropertyWrapper(["UpperCase", "SpaceBetween"])
@MainActor
class MostlyUpperCasedClass {
    
    var text1: String = "hey"
    
    @PropertyWrapperIgnored(["UpperCase"])
    var text2: String = "hey"
        
    
    static var staticText: String = "hey"

    @PropertyWrapperIgnored(["UpperCase", "SpaceBetween"])
    var someInt: Int = 5
    
}

let myClass = MostlyUpperCasedClass()
print(myClass.text1) // H   E   Y
print(myClass.text2) // h e y
print(MostlyUpperCasedClass.staticText) // H   E   Y

```

### Macro Expansion 
![](./demo.png)
