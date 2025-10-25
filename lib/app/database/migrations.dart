// Database migration for visits table
// This is a conceptual file to document the required database schema

/*
  Table: visits
  Purpose: Store property visit information

  Schema:
  - id: UUID (Primary Key)
  - property_id: UUID (Foreign Key to properties table)
  - tenant_id: UUID (Foreign Key to tenants table)
  - visit_date: TIMESTAMP (Date and time of the visit)
  - status: TEXT (pending, confirmed, cancelled, completed)
  - notes: TEXT (Optional notes about the visit)
  - created_at: TIMESTAMP (Record creation timestamp)
  - updated_at: TIMESTAMP (Record last update timestamp)

  SQL to create the table:
  
  CREATE TABLE visits (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    property_id UUID REFERENCES properties(id) ON DELETE CASCADE,
    tenant_id UUID REFERENCES tenants(id) ON DELETE CASCADE,
    visit_date TIMESTAMP NOT NULL,
    status TEXT DEFAULT 'pending' CHECK (status IN ('pending', 'confirmed', 'cancelled', 'completed')),
    notes TEXT,
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW()
  );

  CREATE INDEX idx_visits_property_id ON visits(property_id);
  CREATE INDEX idx_visits_tenant_id ON visits(tenant_id);
  CREATE INDEX idx_visits_visit_date ON visits(visit_date);
  CREATE INDEX idx_visits_status ON visits(status);
*/

class VisitsMigration {
  // This class is for documentation purposes only
  // Actual database migration would be handled by Supabase directly
  
  static const String tableName = 'visits';
  
  static const String createTableSQL = '''
    CREATE TABLE IF NOT EXISTS visits (
      id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
      property_id UUID REFERENCES properties(id) ON DELETE CASCADE,
      tenant_id UUID REFERENCES tenants(id) ON DELETE CASCADE,
      visit_date TIMESTAMP NOT NULL,
      status TEXT DEFAULT 'pending' CHECK (status IN ('pending', 'confirmed', 'cancelled', 'completed')),
      notes TEXT,
      created_at TIMESTAMP DEFAULT NOW(),
      updated_at TIMESTAMP DEFAULT NOW()
    );
  ''';
  
  static const String createIndexesSQL = '''
    CREATE INDEX IF NOT EXISTS idx_visits_property_id ON visits(property_id);
    CREATE INDEX IF NOT EXISTS idx_visits_tenant_id ON visits(tenant_id);
    CREATE INDEX IF NOT EXISTS idx_visits_visit_date ON visits(visit_date);
    CREATE INDEX IF NOT EXISTS idx_visits_status ON visits(status);
  ''';
}