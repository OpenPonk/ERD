# ER Diagram

The **ER Diagram** (Entity-Relationship diagram) models conceptual database schemas using Chen-style entities, relationships, attributes, participation constraints, and specialization hierarchies.

![ER Diagram University Specialization example](../images/notation-erd.png)

## Palette, Properties, and Quick-Create Adornments

| Group | Palette Tools | Key Properties |
| --- | --- | --- |
| **Entities** | **Regular Entity**, **Weak Entity** | **Name**, **Weak** checkbox. |
| **Relations** | **Regular Relation**, **Identifying Relation** | **Name**, **Identifying** checkbox. |
| **Attributes** | **Regular Attribute**, **Derived Attribute**, **Multivalued Attribute**, **Key Attribute** | **Name**, **Derived**, **Multivalued**, and **Key Value** checkboxes. |
| **Connections** | **Regular Connection**, **Total Connection**, **Inheritance Connection** | **Name** (for cardinality labels such as `1`, `N`, `0..*`), **Total** (double line), and **Inheritance** checkboxes. |
| **Specialization Extensions** | **Custom State**, **Union**, **Disjoint**, **Overlapping** | **Name**, **Union**, **Disjoint**, and **Overlapping** checkboxes. |

You can change an element's variant at any time in **Properties** without recreating it (for example, turning a regular attribute into a **Key Value** attribute or a regular connection into a **Total** connection).

**Quick-create adornments:** Select an entity or other node to reveal small icon buttons next to its border for quickly creating a connected attribute, relation, or connection.

## Notation-Specific Tools and Workflows

- **GraphML Export and Import:**
  - Click **Model → Export as GraphML...** to save the ER model to a `.graphml` (or `.xml`) file.
  - Click **Model → Import from GraphML...** to load an ER model from a GraphML file into the active editor; OpenPonk refreshes the **Project Tree**, displays all imported elements, and arranges them automatically.
- **Automatic layouts:** Use **Diagram → Layout** (**Hierarchical**, **Tree**, **Dominance Tree**, **Grid**) to tidy up large schemas (see [Working with Diagrams](../working-with-diagrams.md)).

## Built-In Examples

Open an example directly inside OpenPonk, or select **ER Diagram** under **Quick Start** in **OpenPonk Project Browser**:

- [Open Order Management ERD](openponk://template/OPErdPlugin/Order%20Management%20ERD) — Entities (`Customer`, `Order`, `Item`), key attributes, and relationships (`places`, `contains`).
- [Open University Specialization ERD](openponk://template/OPErdPlugin/University%20Specialization%20ERD) — Disjoint specialization hierarchy dividing `Person` into `Teacher` and `Student`.
