# Data Dictionary — Logical Design (No Oracle types yet — Phase IV)
# Africa Gas Flaring Compliance System

### COUNTRY
| Column | Meaning | Required? | Unique? |
| country_id | PK, surrogate ID | Yes | Yes |
| country_name | e.g. Nigeria, Algeria, Libya | Yes | Yes |
| region | e.g. North Africa, West Africa | No | No |

### OIL_FIELD
| Column | Meaning | Required? | Unique? |
| field_id | PK | Yes | Yes |
| field_name | e.g. Gara, NULL if unknown in Link 1 | No | No |
| field_type | OIL / GAS / NULL | No | No |
| country_id | FK → COUNTRY | Yes | No |

### OPERATOR
| Column | Meaning | Required? | Unique? |
| operator_id | PK | Yes | Yes |
| operator_name | e.g. Sonatrach | Yes | Yes |

### FLARE_SITE
| Column | Meaning | Required? | Unique? |
| flare_code | PK, from Link 1 `id` e.g. m_1, m_100 | Yes | Yes |
| latitude | From `lat` | Yes | No |
| longitude | From `lon` | Yes | No |
| location_type | ONSHORE / OFFSHORE from `Location` | Yes | No |
| country_id | FK → COUNTRY | Yes | No |
| operator_id | FK → OPERATOR, NULL if NA in source | No | No |
| field_id | FK → OIL_FIELD, NULL if NA in source | No | No |

### SATELLITE_VOLUME — From Link 1, main fact
| Column | Meaning | Required? | Unique? |
| flare_code | FK → FLARE_SITE + part of PK | Yes | No (composite) |
| year_val | e.g. 2012-2025 | Yes | No (composite) |
| volume_bcm | From `BCM` | Yes | No |
| source | Always 'GFMR_SATELLITE' | Yes | No |
PK: (flare_code, year_val)

### REPORTED_VOLUME — Simulated, labelled
| Column | Meaning | Required? | Unique? |
| flare_code | FK → FLARE_SITE | Yes | No |
| year_val | Year reported | Yes | No |
| volume_bcm | Operator-reported volume | Yes | No |
| source | Always 'OPERATOR_SIMULATED' | Yes | No |
PK: (flare_code, year_val)

### EMISSION_FACTOR
| Column | Meaning | Required? | Unique? |
| factor_id | PK | Yes | Yes |
| gas_type | CO2, CH4 | Yes | No |
| factor_value | MtCO2e per BCM — from Link 3: 389 / 151 ≈ 2.58 | Yes | No |
| year_val | Year factor applies to | Yes | No |

### GAS_PRICE
| Column | Meaning | Required? | Unique? |
| price_id | PK | Yes | Yes |
| year_val | Year | Yes | No |
| price_per_bcm | Simulated price per BCM | Yes | No |
| currency | USD | Yes | No |

### FLARING_PERMIT
| Column | Meaning | Required? | Unique? |
| permit_id | PK | Yes | Yes |
| flare_code | FK → FLARE_SITE | Yes | No |
| allowed_bcm | Max allowed volume per year | Yes | No |
| valid_from / valid_to | Permit period | Yes | No |
| status | ACTIVE / EXPIRED / REVOKED | Yes | No |

### PENALTY_RULE
| Column | Meaning | Required? | Unique? |
| rule_id | PK | Yes | Yes |
| min_excess_bcm | Lower bound of excess | Yes | No |
| max_excess_bcm | Upper bound | No | No |
| penalty_per_bcm | Fine per BCM excess | Yes | No |
| description | e.g. Grade 1, Grade 2 | Yes | No |

### VIOLATION
| Column | Meaning | Required? | Unique? |
| violation_id | PK | Yes | Yes |
| flare_code | FK → FLARE_SITE | Yes | No |
| year_val | Year of violation | Yes | No |
| satellite_bcm | From SATELLITE_VOLUME | Yes | No |
| reported_bcm | From REPORTED_VOLUME | Yes | No |
| difference_pct | (Sat - Rep)/Sat × 100 | Yes | No |
| status | OPEN / REVIEWED / PENALISED | Yes | No |

### AUDIT_LOG
| Column | Meaning | Required? | Unique? |
| log_id | PK | Yes | Yes |
| table_name | Table changed | Yes | No |
| action | INSERT / UPDATE / DELETE | Yes | No |
| old_value / new_value | Before / after | No | No |
| changed_by | User | Yes | No |
| changed_at | Timestamp | Yes | No |
