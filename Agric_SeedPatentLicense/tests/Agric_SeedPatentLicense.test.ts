;; Agricultural Patent Licensing Test Suite

;; Test accounts
(define-constant seed-company 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
(define-constant farmer-1 'ST1SJ3DTE5DN7X54YDH5D64R3BCB6A2AG2ZQ8YPD5)
(define-constant farmer-2 'ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG)
(define-constant researcher 'ST2JHG361ZXG51QTKY2NQCVBPPRRE2KZB1HR05NNC)
(define-constant biotech-firm 'ST2NEB84ASENDXKYGJPQW86YXQCEFEX2ZQPG87ND)

;; ============================================================================
;; Test 1: Register Seed Patent
;; ============================================================================

(define-public (test-register-seed-patent)
    (let
        (
            (result (contract-call? .agri-patent-licensing register-patent
                "DroughtMaster-2000"
                u"High-yield drought-resistant wheat variety with 30% improved water efficiency"
                u1  ;; Seed type
                u1  ;; Cereals
                "DRO2000-MARKER-XYZ123"
                "ipfs://QmSeedPatent123"
                u5000000    ;; 5 STX base license fee
                u100        ;; Royalty per unit
                u10000000   ;; 10 STX breeding rights fee
                u31536000   ;; ~1 year validity (in abstract time units)
            ))
        )
        (print { test: "register-seed-patent", result: result })
        result
    )
)

;; ============================================================================
;; Test 2: Register Biotech Patent
;; ============================================================================

(define-public (test-register-biotech-patent)
    (let
        (
            (result (contract-call? .agri-patent-licensing register-patent
                "CrispGrow-V3"
                u"CRISPR-based gene editing technology for enhanced photosynthesis"
                u5  ;; Biotech type
                u2  ;; Vegetables
                "CRISPR-PS-ENHANCE-789"
                "ipfs://QmBiotechPatent456"
                u20000000   ;; 20 STX base license fee
                u500        ;; Royalty per unit
                u50000000   ;; 50 STX breeding rights fee
                u63072000   ;; ~2 years validity
            ))
        )
        (print { test: "register-biotech-patent", result: result })
        result
    )
)

;; ============================================================================
;; Test 3: Add Co-Inventor
;; ============================================================================

(define-public (test-add-co-inventor)
    (begin
        (let
            (
                (patent-id (try! (contract-call? .agri-patent-licensing register-patent
                    "TeamDeveloped Hybrid"
                    u"Collaborative breeding program result"
                    u2  ;; Genetics
                    u4  ;; Legumes
                    "TEAM-HYBRID-456"
                    "ipfs://QmTeamPatent789"
                    u8000000
                    u200
                    u15000000
                    u31536000
                )))
            )
            (let
                (
                    (add-result (contract-call? .agri-patent-licensing add-co-inventor
                        patent-id
                        researcher
                        u3000  ;; 30% share
                        "Lead Geneticist"
                    ))
                )
                (print { 
                    test: "add-co-inventor",
                    patent-id: patent-id,
                    result: add-result
                })
                add-result
            )
        )
    )
)

;; ============================================================================
;; Test 4: Acquire Commercial License
;; ============================================================================

(define-public (test-acquire-commercial-license)
    (begin
        (let
            (
                (patent-id (try! (contract-call? .agri-patent-licensing register-patent
                    "YieldBoost Corn"
                    u"High-yield corn variety for commercial farming"
                    u1
                    u1
                    "YIELD-CORN-999"
                    "ipfs://QmCornPatent999"
                    u3000000
                    u150
                    u8000000
                    u31536000
                )))
            )
            (print { test: "acquire-license-setup", patent-id: patent-id })
            
            (let
                (
                    (license-result (contract-call? .agri-patent-licensing acquire-license
                        patent-id
                        u1  ;; Commercial license
                        "Iowa-USA"
                        u500    ;; 500 hectares
                        u15768000  ;; ~6 months
                        false   ;; No breeding rights
                    ))
                )
                (print { test: "acquire-commercial-license", result: license-result })
                license-result
            )
        )
    )
)

;; ============================================================================
;; Test 5: Acquire License with Breeding Rights
;; ============================================================================

(define-public (test-acquire-breeding-license)
    (begin
        (let
            (
                (patent-id (try! (contract-call? .agri-patent-licensing register-patent
                    "BreedBase Tomato"
                    u"Foundation variety for breeding programs"
                    u1
                    u2
                    "BREED-TOMATO-555"
                    "ipfs://QmTomatoPatent555"
                    u4000000
                    u100
                    u12000000
                    u31536000
                )))
            )
            (let
                (
                    (license-result (contract-call? .agri-patent-licensing acquire-license
                        patent-id
                        u3  ;; Breeding license
                        "California-USA"
                        u100    ;; 100 hectares
                        u31536000  ;; 1 year
                        true    ;; Include breeding rights
                    ))
                )
                (print { test: "acquire-breeding-license", result: license-result })
                license-result
            )
        )
    )
)

;; ============================================================================
;; Test 6: Create Sub-License
;; ============================================================================

(define-public (test-create-sub-license)
    (begin
        (let
            (
                (patent-id (try! (contract-call? .agri-patent-licensing register-patent
                    "SubLicense Test"
                    u"Patent for testing sub-licensing"
                    u2
                    u3
                    "SUB-TEST-111"
                    "ipfs://QmSubTest111"
                    u5000000
                    u200
                    u15000000
                    u31536000
                )))
            )
            (let
                (
                    (license-id (try! (contract-call? .agri-patent-licensing acquire-license
                        patent-id
                        u3
                        "France"
                        u200
                        u31536000
                        true
                    )))
                )
                (let
                    (
                        (sub-license-result (contract-call? .agri-patent-licensing create-sub-license
                            license-id
                            researcher
                            "Cross-breeding with local varieties"
                            u50     ;; 50 permitted crosses
                            u2000   ;; 20% royalty share
                        ))
                    )
                    (print { 
                        test: "create-sub-license",
                        parent-license: license-id,
                        result: sub-license-result
                    })
                    sub-license-result
                )
            )
        )
    )
)

;; ============================================================================
;; Test 7: Report Harvest
;; ============================================================================

(define-public (test-report-harvest)
    (begin
        (let
            (
                (patent-id (try! (contract-call? .agri-patent-licensing register-patent
                    "Harvest Tracking Test"
                    u"Patent for testing harvest reporting"
                    u1
                    u1
                    "HARVEST-TEST-222"
                    "ipfs://QmHarvestTest222"
                    u3000000
                    u100
                    u8000000
                    u31536000
                )))
            )
            (let
                (
                    (license-id (try! (contract-call? .agri-patent-licensing acquire-license
                        patent-id
                        u1
                        "Brazil"
                        u1000
                        u31536000
                        false
                    )))
                )
                (let
                    (
                        (harvest-result (contract-call? .agri-patent-licensing report-harvest
                            license-id
                            u1      ;; Season 1
                            u800    ;; 800 hectares planted
                            u5000   ;; 5000 kg per hectare
                            u40000000  ;; 40 STX market value
                        ))
                    )
                    (print { 
                        test: "report-harvest",
                        license-id: license-id,
                        result: harvest-result
                    })
                    harvest-result
                )
            )
        )
    )
)

;; ============================================================================
;; Test 8: Pay Royalty
;; ============================================================================

(define-public (test-pay-royalty)
    (begin
        (let
            (
                (patent-id (try! (contract-call? .agri-patent-licensing register-patent
                    "Royalty Payment Test"
                    u"Patent for testing royalty payments"
                    u1
                    u1
                    "ROYALTY-TEST-333"
                    "ipfs://QmRoyaltyTest333"
                    u3000000
                    u100
                    u8000000
                    u31536000
                )))
            )
            (let
                (
                    (license-id (try! (contract-call? .agri-patent-licensing acquire-license
                        patent-id
                        u1
                        "Argentina"
                        u500
                        u31536000
                        false
                    )))
                )
                ;; Report harvest first
                (try! (contract-call? .agri-patent-licensing report-harvest
                    license-id
                    u1
                    u400
                    u4000
                    u20000000
                ))
                
                ;; Now pay royalty
                (let
                    (
                        (payment-result (contract-call? .agri-patent-licensing pay-royalty
                            license-id
                            u1  ;; Season 1
                        ))
                    )
                    (print { 
                        test: "pay-royalty",
                        license-id: license-id,
                        result: payment-result
                    })
                    payment-result
                )
            )
        )
    )
)

;; ============================================================================
;; Test 9: Update Patent Pricing
;; ============================================================================

(define-public (test-update-pricing)
    (begin
        (let
            (
                (patent-id (try! (contract-call? .agri-patent-licensing register-patent
                    "Pricing Update Test"
                    u"Patent for testing price updates"
                    u1
                    u5
                    "PRICE-TEST-444"
                    "ipfs://QmPriceTest444"
                    u5000000
                    u150
                    u10000000
                    u31536000
                )))
            )
            (let
                (
                    (update-result (contract-call? .agri-patent-licensing update-patent-pricing
                        patent-id
                        u7000000    ;; New license fee
                        u200        ;; New royalty per unit
                    ))
                )
                (print { 
                    test: "update-pricing",
                    patent-id: patent-id,
                    result: update-result
                })
                update-result
            )
        )
    )
)

;; ============================================================================
;; Test 10: Set Territory Restriction
;; ============================================================================

(define-public (test-territory-restriction)
    (begin
        (let
            (
                (patent-id (try! (contract-call? .agri-patent-licensing register-patent
                    "Territory Test"
                    u"Patent for testing territory restrictions"
                    u1
                    u1
                    "TERRITORY-TEST-555"
                    "ipfs://QmTerritoryTest555"
                    u4000000
                    u100
                    u9000000
                    u31536000
                )))
            )
            (let
                (
                    (territory-result (contract-call? .agri-patent-licensing set-territory-restriction
                        patent-id
                        "Germany"
                        true    ;; Exclusive
                        u10000  ;; Max 10,000 hectares
                    ))
                )
                (print { 
                    test: "set-territory-restriction",
                    patent-id: patent-id,
                    result: territory-result
                })
                territory-result
            )
        )
    )
)

;; ============================================================================
;; Test 11: Share Research Data
;; ============================================================================

(define-public (test-share-research-data)
    (begin
        (let
            (
                (patent-id (try! (contract-call? .agri-patent-licensing register-patent
                    "Research Sharing Test"
                    u"Patent for testing data sharing"
                    u5
                    u2
                    "RESEARCH-TEST-666"
                    "ipfs://QmResearchTest666"
                    u15000000
                    u300
                    u30000000
                    u31536000
                )))
            )
            (let
                (
                    (share-result (contract-call? .agri-patent-licensing share-research-data
                        patent-id
                        researcher
                        "ipfs://QmResearchData123"
                        u2  ;; Access level 2
                    ))
                )
                (print { 
                    test: "share-research-data",
                    patent-id: patent-id,
                    result: share-result
                })
                share-result
            )
        )
    )
)

;; ============================================================================
;; Test 12: Renew License
;; ============================================================================

(define-public (test-renew-license)
    (begin
        (let
            (
                (patent-id (try! (contract-call? .agri-patent-licensing register-patent
                    "Renewal Test"
                    u"Patent for testing license renewal"
                    u1
                    u1
                    "RENEW-TEST-777"
                    "ipfs://QmRenewTest777"
                    u4000000
                    u100
                    u8000000
                    u63072000
                )))
            )
            (let
                (
                    (license-id (try! (contract-call? .agri-patent-licensing acquire-license
                        patent-id
                        u1
                        "Canada"
                        u300
                        u15768000
                        false
                    )))
                )
                (let
                    (
                        (renewal-result (contract-call? .agri-patent-licensing renew-license
                            license-id
                            u15768000  ;; Additional 6 months
                        ))
                    )
                    (print { 
                        test: "renew-license",
                        license-id: license-id,
                        result: renewal-result
                    })
                    renewal-result
                )
            )
        )
    )
)

;; ============================================================================
;; Test 13: Transfer License
;; ============================================================================

(define-public (test-transfer-license)
    (begin
        (let
            (
                (patent-id (try! (contract-call? .agri-patent-licensing register-patent
                    "Transfer Test"
                    u"Patent for testing license transfer"
                    u1
                    u1
                    "TRANSFER-TEST-888"
                    "ipfs://QmTransferTest888"
                    u3000000
                    u100
                    u7000000
                    u31536000
                )))
            )
            (let
                (
                    (license-id (try! (contract-call? .agri-patent-licensing acquire-license
                        patent-id
                        u1
                        "Australia"
                        u400
                        u31536000
                        false
                    )))
                )
                (let
                    (
                        (transfer-result (contract-call? .agri-patent-licensing transfer-license
                            license-id
                            farmer-2
                        ))
                    )
                    (print { 
                        test: "transfer-license",
                        license-id: license-id,
                        result: transfer-result
                    })
                    transfer-result
                )
            )
        )
    )
)

;; ============================================================================
;; Test 14: Calculate License Cost
;; ============================================================================

(define-public (test-calculate-license-cost)
    (begin
        (let
            (
                (patent-id (try! (contract-call? .agri-patent-licensing register-patent
                    "Cost Calculation Test"
                    u"Patent for testing cost calculation"
                    u1
                    u1
                    "COST-TEST-999"
                    "ipfs://QmCostTest999"
                    u5000000
                    u100
                    u10000000
                    u31536000
                )))
            )
            (let
                (
                    (cost-calculation (contract-call? .agri-patent-licensing calculate-total-license-cost
                        patent-id
                        u1000   ;; 1000 hectares
                        true    ;; Include breeding rights
                    ))
                )
                (print { 
                    test: "calculate-license-cost",
                    patent-id: patent-id,
                    result: cost-calculation
                })
                cost-calculation
            )
        )
    )
)

;; ============================================================================
;; Test 15: Revoke License
;; ============================================================================

(define-public (test-revoke-license)
    (begin
        (let
            (
                (patent-id (try! (contract-call? .agri-patent-licensing register-patent
                    "Revoke Test"
                    u"Patent for testing license revocation"
                    u1
                    u1
                    "REVOKE-TEST-AAA"
                    "ipfs://QmRevokeTestAAA"
                    u3000000
                    u100
                    u7000000
                    u31536000
                )))
            )
            (let
                (
                    (license-id (try! (contract-call? .agri-patent-licensing acquire-license
                        patent-id
                        u1
                        "India"
                        u500
                        u31536000
                        false
                    )))
                )
                (let
                    (
                        (revoke-result (contract-call? .agri-patent-licensing revoke-license
                            license-id
                        ))
                    )
                    (print { 
                        test: "revoke-license",
                        license-id: license-id,
                        result: revoke-result
                    })
                    revoke-result
                )
            )
        )
    )
)

;; ============================================================================
;; Run All Tests
;; ============================================================================

(define-public (run-all-tests)
    (begin
        (print "=== Starting Agricultural Patent Licensing Test Suite ===")
        
        (try! (test-register-seed-patent))
        (print "✓ Test 1: Register Seed Patent")
        
        (try! (test-register-biotech-patent))
        (print "✓ Test 2: Register Biotech Patent")
        
        (try! (test-add-co-inventor))
        (print "✓ Test 3: Add Co-Inventor")
        
        (try! (test-update-pricing))
        (print "✓ Test 9: Update Patent Pricing")
        
        (try! (test-territory-restriction))
        (print "✓ Test 10: Set Territory Restriction")
        
        (try! (test-share-research-data))
        (print "✓ Test 11: Share Research Data")
        
        (try! (test-calculate-license-cost))
        (print "✓ Test 14: Calculate License Cost")
        
        (print "=== Test Suite Completed ===")
        (ok true)
    )
)
