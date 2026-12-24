#if Forest || Selectors
    import ASCII
    public import WHATWG_DOM

    extension WHATWG.DOM {

        public struct Name: Sendable {

            public let namespace: Namespace?
            public let prefix: String?
            public let local: String

            public init(local: String, prefix: String? = nil, namespace: Namespace? = nil) {
                self.namespace = namespace
                self.prefix = prefix
                self.local = local
            }
        }
    }

    extension WHATWG.DOM.Name {

        public init(element qualified: String, namespace: WHATWG.DOM.Namespace?) throws(WHATWG.DOM.Error) {
            try self.init(qualified, namespace: namespace, isValid: Self.isElement)
        }

        public init(attribute qualified: String, namespace: WHATWG.DOM.Namespace?) throws(WHATWG.DOM.Error) {
            try self.init(qualified, namespace: namespace, isValid: Self.isAttribute)
        }

        private init(
            _ qualified: String,
            namespace: WHATWG.DOM.Namespace?,
            isValid: (String) -> Bool
        ) throws(WHATWG.DOM.Error) {
            var prefix: String?
            var local = qualified
            if let colon = qualified.utf8.firstIndex(of: 0x3A) {
                let before = String(qualified[..<colon])
                guard Self.isPrefix(before) else { throw .invalidCharacter }
                prefix = before
                local = String(qualified[qualified.utf8.index(after: colon)...])
            }
            guard isValid(local) else { throw .invalidCharacter }
            let isDeclaration = qualified == "xmlns" || prefix == "xmlns"
            guard prefix == nil || namespace != nil,
                prefix != "xml" || namespace == .xml,
                isDeclaration == (namespace == .xmlns)
            else { throw .namespace }
            self.init(local: local, prefix: prefix, namespace: namespace)
        }
    }

    extension WHATWG.DOM.Name {

        public var qualified: String {
            prefix.map { "\($0):\(local)" } ?? local
        }

        func matches(_ local: String, _ namespace: WHATWG.DOM.Namespace?) -> Bool {
            self.local.isIdentical(to: local) && self.namespace == namespace
        }

        func matches(qualified other: String) -> Bool {
            prefix == nil ? local.isIdentical(to: other) : qualified.isIdentical(to: other)
        }

        static func isPrefix(_ name: String) -> Bool {
            !name.isEmpty && name.excludes("/>")
        }

        static func isAttribute(_ name: String) -> Bool {
            !name.isEmpty && name.excludes("/=>")
        }

        static func isElement(_ name: String) -> Bool {
            guard let first = name.utf8.first else { return false }
            if ASCII.Classification.isLetter(first) { return name.excludes("/>") }
            guard first == 0x3A || first == 0x5F || first >= 0x80 else { return false }
            return name.utf8.allSatisfy { unit in
                ASCII.Classification.isLetter(unit) || ASCII.Classification.isDigit(unit)
                    || unit == 0x2D || unit == 0x2E || unit == 0x3A || unit == 0x5F || unit >= 0x80
            }
        }
    }

    extension WHATWG.DOM.Name: Equatable {

        public static func == (left: Self, right: Self) -> Bool {
            guard left.matches(right.local, right.namespace) else { return false }
            return switch (left.prefix, right.prefix) {
            case (nil, nil): true
            case (let left?, let right?): left.isIdentical(to: right)
            default: false
            }
        }
    }
#endif
