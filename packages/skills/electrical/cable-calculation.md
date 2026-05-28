# Skill: Calculate Cable Size

## Description
Calculates recommended cable size for electrical installations based on load, voltage, distance, and installation type. Uses NEC/IEC standard formulas.

## How to Use
```
User: Calculate cable size for 150kW load, 380V voltage, 200m distance, conduit installation
```

## Instructions for AI
1. Collect: load_kw, voltage, distance_m, installation_type
2. Validate all parameters within safe limits
3. Calculate:
   - Current = (load_kw × 1000) / voltage
   - Voltage drop check using standard tables
   - Select appropriate cable size from NEC/IEEE tables
4. Query existing spatial data for route constraints (optional)
5. Store calculation in cable_calculations table
6. Return recommendation with installation notes

## Required Fields
- load_kw (required): 1-10000
- voltage (required): 220 | 380 | 6600 | 20000
- distance_m (required): 1-5000
- installation_type (required): conduit | direct_burial | aerial

## Calculation Logic
```
Current (A) = (Load kW × 1000) / Voltage

For conduit installation:
- 16A → 2.5mm²
- 25A → 4mm²
- 35A → 6mm²
- 50A → 10mm²
- 70A → 16mm²
- 95A → 25mm²
- 120A → 35mm²
- 150A → 50mm²
```

## Return Format
```json
{
  "load_kw": 150,
  "voltage": 380,
  "distance_m": 200,
  "calculated_current_a": 394.7,
  "recommended_cable_size": "95mm²",
  "voltage_drop_percent": 2.1,
  "installation_type": "conduit",
  "notes": "Cable size adequate for installation. Verify actual load before finalizing."
}
```
