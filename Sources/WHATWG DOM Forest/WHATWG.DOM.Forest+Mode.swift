#if Forest || Selectors
    public import WHATWG_DOM

    extension WHATWG.DOM.Forest {

        public mutating func set(_ mode: WHATWG.DOM.Document.Mode, of document: WHATWG.DOM.Node) {
            var properties = properties(of: document)
            properties.mode = mode
            self[slot: self.document(of: document)].content = .document(properties)
        }
    }
#endif
