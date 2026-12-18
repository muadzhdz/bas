package controllers

import (
	"encoding/json"
	"net/http"
	"net/http/httptest"
	"strings"
	"testing"
)

func TestAllTablesRegistryHas17Tables(t *testing.T) {
	if len(AllTables) != 17 {
		t.Fatalf("expected 17 tables, got %d", len(AllTables))
	}

	seen := map[string]bool{}
	for _, spec := range AllTables {
		if spec.Name == "" || spec.PK == "" || len(spec.Columns) == 0 {
			t.Fatalf("incomplete TableSpec: %+v", spec)
		}
		if seen[spec.Name] {
			t.Fatalf("duplicate table name: %s", spec.Name)
		}
		seen[spec.Name] = true
	}
}

func TestValidatePayloadRules(t *testing.T) {
	var fakultas *TableSpec
	var user *TableSpec
	for _, s := range AllTables {
		if s.Name == "fakultas" {
			fakultas = s
		}
		if s.Name == "user" {
			user = s
		}
	}

	// Unknown field rejected
	_, _, msg := validatePayload(fakultas, map[string]interface{}{
		"kd_fakultas":   "1",
		"nama_fakultas": "FTI",
		"name_fakultas": "FIT",
		"nama_singkat":  "FTI",
		"bogus":         "x",
	}, true)
	if msg == "" {
		t.Fatalf("expected error for unknown field")
	}

	// Missing required rejected on create
	_, _, msg = validatePayload(fakultas, map[string]interface{}{
		"kd_fakultas": "1",
	}, true)
	if msg == "" {
		t.Fatalf("expected error for missing required fields")
	}

	// MaxLen exceeded rejected
	_, _, msg = validatePayload(fakultas, map[string]interface{}{
		"kd_fakultas":   "12",
		"nama_fakultas": "FTI",
		"name_fakultas": "FIT",
		"nama_singkat":  "FTI",
	}, true)
	if msg == "" {
		t.Fatalf("expected error for kd_fakultas max length")
	}

	// Readable columns for user must exclude write-only pass & pass_sha1
	for _, c := range user.readableColumns() {
		if c.Name == "pass" || c.Name == "pass_sha1" {
			t.Fatalf("sensitive column %s must be WriteOnly", c.Name)
		}
	}
}

func TestAuthLoginValidation(t *testing.T) {
	req := httptest.NewRequest(http.MethodPost, "/auth/login", strings.NewReader(`{"userid":"12523030"}`))
	rec := httptest.NewRecorder()
	AuthLogin(rec, req)

	if rec.Code != http.StatusBadRequest {
		t.Fatalf("expected 400 for missing password, got %d", rec.Code)
	}

	var resp map[string]interface{}
	if err := json.NewDecoder(rec.Body).Decode(&resp); err != nil {
		t.Fatalf("expected JSON response: %v", err)
	}
	if resp["status"] != false {
		t.Fatalf("expected status=false, got %v", resp["status"])
	}
}
