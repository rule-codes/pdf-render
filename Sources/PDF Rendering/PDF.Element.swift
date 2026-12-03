public import ISO_32000

extension ISO.`32000` {

    public struct Element<Tag, Content: ISO.`32000`.View> {

        public let tag: Tag

        public let content: Content

        public init(tag: Tag, @ISO.`32000`.Builder content: () -> Content) {
            self.tag = tag
            self.content = content()
        }
    }
}

extension ISO.`32000`.Element: Sendable where Tag: Sendable, Content: Sendable {}

extension ISO.`32000`.Element: ISO.`32000`.View {
    public var body: some ISO.`32000`.View {
        content
    }

    public static func _render(_ view: Self, context: inout ISO.`32000`.Context) throws(ISO.`32000`.Context.Text.Error) {

        let (tagName, properties) = markedContentInfo(for: view.tag)

        if let properties, !properties.isEmpty {
            context.currentPageBuilder.beginMarkedContent(tag: tagName, properties: properties)
        } else {
            context.currentPageBuilder.beginMarkedContent(tag: tagName)
        }

        try Content._render(view.content, context: &context)

        context.currentPageBuilder.endMarkedContent()
    }

    private static func markedContentInfo(
        for tag: Tag
    ) -> (ISO.`32000`.COS.Name, ISO.`32000`.COS.Dictionary?) {

        if Tag.self == ISO.`32000`.Table.self {
            let table = unsafe unsafeBitCast(tag, to: ISO.`32000`.Table.self)
            var props: ISO.`32000`.COS.Dictionary? = nil
            if let summary = table.summary {
                props = [.summary: .string(ISO.`32000`.COS.StringValue(summary))]
            }
            return (.table, props)
        }

        if Tag.self == ISO.`32000`.TR.self {
            return (.tr, nil)
        }

        if Tag.self == ISO.`32000`.TH.self {
            let th = unsafe unsafeBitCast(tag, to: ISO.`32000`.TH.self)
            var props: ISO.`32000`.COS.Dictionary = [:]
            if th.row.span != 1 {
                props[.rowSpan] = .integer(Int64(th.row.span))
            }
            if th.col.span != 1 {
                props[.colSpan] = .integer(Int64(th.col.span))
            }
            if !th.headers.isEmpty {
                props[.headers] = .array(th.headers.map { .string(ISO.`32000`.COS.StringValue($0)) })
            }
            if let scope = th.scope {
                props[.scope] = .name(scope.name)
            }
            if let short = th.short {
                props[.short] = .string(ISO.`32000`.COS.StringValue(short))
            }
            return (.th, props.isEmpty ? nil : props)
        }

        if Tag.self == ISO.`32000`.TD.self {
            let td = unsafe unsafeBitCast(tag, to: ISO.`32000`.TD.self)
            var props: ISO.`32000`.COS.Dictionary = [:]
            if td.row.span != 1 {
                props[.rowSpan] = .integer(Int64(td.row.span))
            }
            if td.col.span != 1 {
                props[.colSpan] = .integer(Int64(td.col.span))
            }
            if !td.headers.isEmpty {
                props[.headers] = .array(td.headers.map { .string(ISO.`32000`.COS.StringValue($0)) })
            }
            return (.td, props.isEmpty ? nil : props)
        }

        if Tag.self == ISO.`32000`.THead.self {
            return (.thead, nil)
        }

        if Tag.self == ISO.`32000`.TBody.self {
            return (.tbody, nil)
        }

        if Tag.self == ISO.`32000`.TFoot.self {
            return (.tfoot, nil)
        }

        do throws(ISO.`32000`.COS.Name.Error) {
            return (try ISO.`32000`.COS.Name(String(describing: Tag.self)), nil)
        } catch {
            return (.span, nil)
        }
    }
}
