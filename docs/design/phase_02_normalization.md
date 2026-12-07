# Phase II — Normalization UNF → 1NF → 2NF → 3NF
# Africa Gas Flaring Compliance System

## Real Raw Row Used For All Steps
From Link 1, real rows:
m_1, -38.78, -62.28, Argentina, 0.0099, 0.9531, 2012, NA, NA, NA, ONSHORE, Small, 9.8512
m_1, -38.78, -62.28, Argentina, 0.0099, 0.9531, 2013, NA, NA, NA, ONSHORE, Small, 9.8512
m_100, 31.00, 7.00, Algeria, 0.0120, 1.1500, 2012, OIL, Sonatrach, Gara, ONSHORE, Small, 12.0000

Note: m_100 values for BCM are illustrative for the pattern; the structure is real from the file.

---

### UNF — Unnormalised Form
One wide row holds everything, including repeated facts and derived facts.

| id | lat | lon | Country | BCM | MMSCFD | Year | Field type | Operator | Field name | Location | Flare Level | Flaring Vol (m m3) |
| m_1 | -38.78 | -62.28 | Argentina | 0.0099 | 0.9531 | 2012 | NA | NA | NA | ONSHORE | Small | 9.8512 |
| m_1 | -38.78 | -62.28 | Argentina | 0.0099 | 0.9531 | 2013 | NA | NA | NA | ONSHORE | Small | 9.8512 |

Problem: Country, lat, lon, Operator, Field name repeat every year. Derived columns duplicate BCM.

### 1NF — First Normal Form
Rule: Every column holds ONE single value, no repeating groups, define a key.

What we removed: Repeating group — the same site facts repeated for every year, and multi-value header `Country, bcm` in Link 2 split into two columns.

Key: (id, Year) — one site in one year is unique.

Example 1NF rows (still one table, but atomic):
| flare_code | latitude | longitude | country_name | volume_bcm | year_val | field_type | operator_name | field_name | location_type |
| m_1 | -38.78 | -62.28 | Argentina | 0.0099 | 2012 | NULL | NULL | NULL | ONSHORE |
| m_1 | -38.78 | -62.28 | Argentina | 0.0099 | 2013 | NULL | NULL | NULL | ONSHORE |
| m_100 | 31.00 | 7.00 | Algeria | 0.0120 | 2012 | OIL | Sonatrach | Gara | ONSHORE |

Dependency removed: Repeating group — site attributes repeated per year.

### 2NF — Second Normal Form
Rule: No partial dependency — every non-key column must depend on the WHOLE key (id, Year), not just part of it.

What moves out:
- latitude, longitude, country, field_type, operator, field_name, location_type depend ONLY on `id`, not on `Year` → move to FLARE_SITE
- volume_bcm depends on BOTH `id` + `Year` → stays in SATELLITE_VOLUME

FLARE_SITE:
| flare_code | latitude | longitude | country_name | field_type | operator_name | field_name | location_type |
| m_1 | -38.78 | -62.28 | Argentina | NULL | NULL | NULL | ONSHORE |
| m_100 | 31.00 | 7.00 | Algeria | OIL | Sonatrach | Gara | ONSHORE |

SATELLITE_VOLUME:
| flare_code | year_val | volume_bcm |
| m_1 | 2012 | 0.0099 |
| m_1 | 2013 | 0.0099 |
| m_100 | 2012 | 0.0120 |

Dependency removed: Partial dependency — site attributes depended only on flare_code, not on (flare_code, Year).

### 3NF — Third Normal Form
Rule: No transitive dependency — no non-key column depends on another non-key column.

What moves out:
1. country_name depends on flare_code via country → move to COUNTRY. FLARE_SITE keeps only country_id (FK).
2. operator_name depends on flare_code via operator → move to OPERATOR. FLARE_SITE keeps only operator_id (FK).
3. field_name + field_type depend on field, not on flare → move to OIL_FIELD. FLARE_SITE keeps only field_id (FK).
4. volume_bcm is raw fact, stays. Emissions and revenue are derived — they go to PL/SQL functions, not stored.

Final 3NF tables (core, full list below):

COUNTRY:
| country_id | country_name |
| 1 | Argentina |
| 2 | Algeria |
| 3 | Nigeria |
| 4 | Libya |

OPERATOR:
| operator_id | operator_name |
| 1 | Sonatrach |
| 2 | NULL / Unknown — handled as NULL FK in FLARE_SITE, not as a fake operator |

OIL_FIELD:
| field_id | field_name | field_type | country_id |
| 1 | Gara | OIL | 2 |

FLARE_SITE:
| flare_code | latitude | longitude | location_type | country_id | operator_id | field_id |
| m_1 | -38.78 | -62.28 | ONSHORE | 1 | NULL | NULL |
| m_100 | 31.00 | 7.00 | ONSHORE | 2 | 1 | 1 |

SATELLITE_VOLUME:
| flare_code | year_val | volume_bcm |
| m_1 | 2012 | 0.0099 |
| m_100 | 2012 | 0.0120 |

Dependency removed: Transitive dependency — country, operator and field details depended on flare_code through another non-key attribute, so they move to their own tables.

Link 2 in 3NF: After unpivot, Link 2 becomes COUNTRY_YEAR_CHECK (Country, Year, volume_bcm) — used only to validate SATELLITE_VOLUME sums.
