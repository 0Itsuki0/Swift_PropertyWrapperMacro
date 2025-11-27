import SwiftCompilerPlugin
import SwiftSyntax
import SwiftSyntaxBuilder
import SwiftSyntaxMacros
import Foundation

private extension DeclSyntaxProtocol {
    var ignoredWrapperList: [String] {
        guard let variable = self.as(VariableDeclSyntax.self) else {
            return []
        }
        let attributes = variable.attributes.filter({$0.attributeName == "PropertyWrapperIgnored"})
        let stringArray: [String] = attributes.flatMap({
            return  $0.as(AttributeSyntax.self)?.stringArrayArguments ?? []
        })
        
        return stringArray.filter({!$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty})
    }
}

private extension AttributeListSyntax.Element {
    var attributeName: String? {
        return self.as(AttributeSyntax.self)?.attributeName.as(IdentifierTypeSyntax.self)?.name.identifier?.name
    }
}

private extension AttributeSyntax {
    var stringArrayArguments: [String] {
        guard let listSyntax = self.arguments?.as(LabeledExprListSyntax.self) else {
            return [] as [String]
        }
        return listSyntax.flatMap(\.stringArrayArguments)
    }
}



private extension LabeledExprSyntax {
    var stringArrayArguments: [String] {
        guard let syntax = self.expression.as(ArrayExprSyntax.self) else {
            return []
        }
        let elements = syntax.elements
        let strings = elements.map(\.stringArgument).filter({$0 != nil}).map({$0!})
        return strings
    }
}


private extension ArrayElementSyntax {
    var stringArgument: String? {
        guard let syntax = self.expression.as(StringLiteralExprSyntax.self) else {
            return nil
        }
        guard let segment = syntax.segments.first?.as(StringSegmentSyntax.self) else {
            return nil
        }
        return segment.content.text
    }
}

public struct PropertyWrapperIgnoredMacro: AccessorMacro {
    public static func expansion(
        of node: AttributeSyntax,
        providingAccessorsOf declaration: some DeclSyntaxProtocol,
        in context: some MacroExpansionContext
    ) throws -> [AccessorDeclSyntax] {
        return []
    }
}

public struct AddPropertyWrappersMacro: MemberAttributeMacro {
    public static func expansion(
        of node: AttributeSyntax,
        attachedTo declaration: some DeclGroupSyntax,
        providingAttributesFor member: some DeclSyntaxProtocol,
        in context: some MacroExpansionContext
    ) throws -> [AttributeSyntax] {

        guard let member = member.as(VariableDeclSyntax.self) else {
            return []
        }
        guard member.bindingSpecifier.text == "var" else {
            return []
        }
        guard let binding = member.bindings.first, binding.accessorBlock == nil else {
            return []
        }
        
        let wrappersToApply = node.stringArrayArguments.filter({!$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty})
        let ignoredWrapperList = member.ignoredWrapperList
        // not using Set().subtracting to preserve repeated ones
        let final = wrappersToApply.filter({!ignoredWrapperList.contains($0)})
        
        return final.map({"@\(raw: $0)"})
    }
}


@main
struct PropertyWrapperMacroPlugin: CompilerPlugin {
    let providingMacros: [Macro.Type] = [
        PropertyWrapperIgnoredMacro.self,
        AddPropertyWrappersMacro.self
    ]
}
