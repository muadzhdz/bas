package controllers

import (
	"encoding/json"
	"net/http"
	"net/http/httptest"
	"strings"
	"testing"

	"api-bas/models"
)

func strPtr(v string) *string { return &v }

func TestNormalizeAndValidateProgramStudi(t *testing.T) {
	tests := []struct {
		name        string
		input       models.ProgramStudi
		requireCode bool
		wantErr     bool
	}{
		{
			name: "valid create payload trims whitespace",
			input: models.ProgramStudi{
				KdProgstudi:   " 2 ",
				NamaProgstudi: " Teknologi Rekayasa ",
				NameProgstudi: " Multimedia Engineering ",
				NamaSingkat:   strPtr(" TR "),
				KdFakultas:    strPtr("1"),
			},
			requireCode: true,
			wantErr:     false,
		},
		{
			name: "missing required fields on create",
			input: models.ProgramStudi{
				KdProgstudi: "2",
			},
			requireCode: true,
			wantErr:     true,
		},
		{
			name: "kd_progstudi longer than 1 rune",
			input: models.ProgramStudi{
				KdProgstudi:   "12",
				NamaProgstudi: "Informatika",
				NameProgstudi: "Informatics",
			},
			requireCode: true,
			wantErr:     true,
		},
		{
			name: "nama_progstudi exceeds 25 chars",
			input: models.ProgramStudi{
				KdProgstudi:   "1",
				NamaProgstudi: strings.Repeat("a", 26),
				NameProgstudi: "Informatics",
			},
			requireCode: true,
			wantErr:     true,
		},
		{
			name: "nama_singkat exceeds 2 chars",
			input: models.ProgramStudi{
				KdProgstudi:   "1",
				NamaProgstudi: "Informatika",
				NameProgstudi: "Informatics",
				NamaSingkat:   strPtr("TRM"),
			},
			requireCode: true,
			wantErr:     true,
		},
		{
			name: "valid update without kd_progstudi in body",
			input: models.ProgramStudi{
				NamaProgstudi: "Informatika",
				NameProgstudi: "Informatics",
			},
			requireCode: false,
			wantErr:     false,
		},
	}

	for _, tc := range tests {
		t.Run(tc.name, func(t *testing.T) {
			p := tc.input
			msg := normalizeAndValidateProgramStudi(&p, tc.requireCode)
			if tc.wantErr && msg == "" {
				t.Fatalf("expected validation error, got empty")
			}
			if !tc.wantErr && msg != "" {
				t.Fatalf("expected no error, got %q", msg)
			}
		})
	}
}

func TestCreateProgramStudiRejectsMalformedAndUnknownFields(t *testing.T) {
	cases := []struct {
		name string
		body string
	}{
		{"invalid json", `{bad json`},
		{"unknown field", `{"kd_progstudi":"1","nama_progstudi":"TI","name_progstudi":"IT","extra":"nope"}`},
		{"missing required", `{"kd_progstudi":"1"}`},
	}

	for _, tc := range cases {
		t.Run(tc.name, func(t *testing.T) {
			req := httptest.NewRequest(http.MethodPost, "/program_studi", strings.NewReader(tc.body))
			rec := httptest.NewRecorder()

			CreateProgramStudi(rec, req)

			if rec.Code != http.StatusBadRequest {
				t.Fatalf("expected 400, got %d", rec.Code)
			}

			var resp map[string]interface{}
			if err := json.NewDecoder(rec.Body).Decode(&resp); err != nil {
				t.Fatalf("expected JSON response: %v", err)
			}
			if resp["status"] != false {
				t.Fatalf("expected status=false, got %v", resp["status"])
			}
		})
	}
}

func TestGetProgramStudiByIDRejectsInvalidID(t *testing.T) {
	req := httptest.NewRequest(http.MethodGet, "/program_studi/123", nil)
	rec := httptest.NewRecorder()

	GetProgramStudiByID(rec, req)

	if rec.Code != http.StatusBadRequest {
		t.Fatalf("expected 400 for multi-char ID, got %d", rec.Code)
	}
}
