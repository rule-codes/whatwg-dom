#if Forest || Selectors
    extension String {

        func isIdentical(to other: String) -> Bool {
            isTriviallyIdentical(to: other)
                || (utf8.count == other.utf8.count && utf8.elementsEqual(other.utf8))
        }

        func holds(_ sequence: String) -> Bool {
            var rest = utf8[...]
            while !rest.starts(with: sequence.utf8) {
                guard !rest.isEmpty else { return false }
                rest.removeFirst()
            }
            return true
        }

        func excludes(_ forbidden: String) -> Bool {
            utf8.allSatisfy { !$0.isDOMWhitespace && $0 != 0 && !forbidden.utf8.contains($0) }
        }
    }

    extension UInt8 {

        var isDOMWhitespace: Bool {
            self == 0x20 || self == 0x09 || self == 0x0A || self == 0x0C || self == 0x0D
        }
    }
#endif
