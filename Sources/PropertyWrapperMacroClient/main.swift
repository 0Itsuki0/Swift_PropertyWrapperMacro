import PropertyWrapperMacro
import Foundation

// String or Data will be a good choice because anything that conforms to Codable can be converted to those
protocol PropertyWrapperable {
    func toString() -> String
    static func fromString(_ string: String) -> Self
}

@propertyWrapper
struct UpperCase<T: PropertyWrapperable> {
    private var text: String = ""
    
    init(wrappedValue: T) {
        self.wrappedValue = wrappedValue
    }
    
    var wrappedValue: T {
        get { return T.fromString(text) }
        set {
            let newValue = newValue.toString()
            text = newValue.localizedUppercase
        }
    }
}

extension UpperCase: PropertyWrapperable {

    static func fromString(_ string: String) -> UpperCase<T> {
        Self(wrappedValue: T.fromString(string))
    }
    
    func toString() -> String {
        self.wrappedValue.toString()
    }
}


@propertyWrapper
struct SpaceBetween<T: PropertyWrapperable> {
    private var text: String = ""
    
    init(wrappedValue: T) {
        self.wrappedValue = wrappedValue
    }
    
    var wrappedValue: T {
        get { return T.fromString(text) }
        set {
            let newValue = newValue.toString()
            text = Array(newValue).map({String($0)}).joined(separator: " ").toString()
        }
    }
}

extension SpaceBetween: PropertyWrapperable {
    static func fromString(_ string: String) -> SpaceBetween<T> {
        Self(wrappedValue: T.fromString(string))
    }
        
    func toString() -> String {
        self.wrappedValue.toString()
    }
}


extension String: PropertyWrapperable {
    static func fromString(_ string: String) -> String {
        return string
    }
    func toString() -> String {
        self
    }
}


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
