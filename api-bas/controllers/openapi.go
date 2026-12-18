package controllers

import (
	"net/http"
)

func openAPIType(c ColumnSpec) map[string]interface{} {
	prop := map[string]interface{}{}
	switch c.Type {
	case ColInt:
		prop["type"] = "integer"
	case ColFloat:
		prop["type"] = "number"
	case ColDate:
		prop["type"] = "string"
		prop["format"] = "date"
	case ColDateTime:
		prop["type"] = "string"
		prop["format"] = "date-time"
	default:
		prop["type"] = "string"
		if c.MaxLen > 0 {
			prop["maxLength"] = c.MaxLen
		}
	}
	if c.Nullable {
		prop["nullable"] = true
	}
	if c.WriteOnly {
		prop["writeOnly"] = true
	}
	if c.Example != nil {
		prop["example"] = c.Example
	}
	return prop
}

func buildExampleObject(spec *TableSpec, isCreate bool) map[string]interface{} {
	ex := map[string]interface{}{}
	for _, c := range spec.Columns {
		if isCreate && spec.AutoIncrement && c.Name == spec.PK {
			continue
		}
		if !isCreate && c.Name == spec.PK {
			continue
		}
		if c.Example != nil {
			ex[c.Name] = c.Example
		}
	}
	return ex
}

func OpenAPISpec(w http.ResponseWriter, r *http.Request) {
	paths := map[string]interface{}{
		"/health": map[string]interface{}{
			"get": map[string]interface{}{
				"tags":    []string{"System"},
				"summary": "Health check server & MySQL",
				"responses": map[string]interface{}{
					"200": map[string]interface{}{"description": "Server dan database sehat"},
				},
			},
		},
		"/auth/login": map[string]interface{}{
			"post": map[string]interface{}{
				"tags":    []string{"Autentikasi"},
				"summary": "Login mahasiswa (verifikasi SHA-1)",
				"requestBody": map[string]interface{}{
					"required": true,
					"content": map[string]interface{}{
						"application/json": map[string]interface{}{
							"schema": map[string]interface{}{
								"type": "object",
								"properties": map[string]interface{}{
									"userid":   map[string]interface{}{"type": "string", "example": "12523030"},
									"password": map[string]interface{}{"type": "string", "example": "12523030"},
								},
								"required": []string{"userid", "password"},
							},
						},
					},
				},
				"responses": map[string]interface{}{
					"200": map[string]interface{}{"description": "Login berhasil"},
					"401": map[string]interface{}{"description": "NPM atau Password salah"},
					"403": map[string]interface{}{"description": "Akun nonaktif"},
				},
			},
		},
	}

	schemas := map[string]interface{}{}

	for _, spec := range AllTables {
		props := map[string]interface{}{}
		required := []string{}
		for _, c := range spec.Columns {
			props[c.Name] = openAPIType(c)
			if c.Required {
				required = append(required, c.Name)
			}
		}

		schemaObj := map[string]interface{}{
			"type":       "object",
			"properties": props,
		}
		if len(required) > 0 {
			schemaObj["required"] = required
		}
		schemas[spec.Name] = schemaObj

		basePath := "/" + spec.Name
		itemPath := basePath + "/{" + spec.PK + "}"

		pkParamType := "string"
		if spec.pkSpec().Type == ColInt {
			pkParamType = "integer"
		}
		pkParam := map[string]interface{}{
			"name":     spec.PK,
			"in":       "path",
			"required": true,
			"schema":   map[string]interface{}{"type": pkParamType},
		}

		paths[basePath] = map[string]interface{}{
			"get": map[string]interface{}{
				"tags":    []string{spec.Tag},
				"summary": "List " + spec.DisplayName,
				"parameters": []map[string]interface{}{
					{
						"name":        "limit",
						"in":          "query",
						"description": "Maksimum jumlah baris (default 100, maks 500)",
						"schema":      map[string]interface{}{"type": "integer", "default": 100},
					},
				},
				"responses": map[string]interface{}{
					"200": map[string]interface{}{"description": "Daftar " + spec.DisplayName},
				},
			},
			"post": map[string]interface{}{
				"tags":    []string{spec.Tag},
				"summary": "Tambah " + spec.DisplayName,
				"requestBody": map[string]interface{}{
					"required": true,
					"content": map[string]interface{}{
						"application/json": map[string]interface{}{
							"schema":  map[string]interface{}{"$ref": "#/components/schemas/" + spec.Name},
							"example": buildExampleObject(spec, true),
						},
					},
				},
				"responses": map[string]interface{}{
					"201": map[string]interface{}{"description": spec.DisplayName + " berhasil ditambahkan"},
					"400": map[string]interface{}{"description": "Validasi gagal"},
					"409": map[string]interface{}{"description": "Data duplikat"},
				},
			},
		}

		paths[itemPath] = map[string]interface{}{
			"get": map[string]interface{}{
				"tags":       []string{spec.Tag},
				"summary":    "Detail " + spec.DisplayName,
				"parameters": []map[string]interface{}{pkParam},
				"responses": map[string]interface{}{
					"200": map[string]interface{}{"description": "Detail " + spec.DisplayName},
					"404": map[string]interface{}{"description": "Data tidak ditemukan"},
				},
			},
			"put": map[string]interface{}{
				"tags":       []string{spec.Tag},
				"summary":    "Ubah " + spec.DisplayName,
				"parameters": []map[string]interface{}{pkParam},
				"requestBody": map[string]interface{}{
					"required": true,
					"content": map[string]interface{}{
						"application/json": map[string]interface{}{
							"schema":  map[string]interface{}{"$ref": "#/components/schemas/" + spec.Name},
							"example": buildExampleObject(spec, false),
						},
					},
				},
				"responses": map[string]interface{}{
					"200": map[string]interface{}{"description": spec.DisplayName + " berhasil diperbarui"},
					"400": map[string]interface{}{"description": "Validasi gagal"},
					"404": map[string]interface{}{"description": "Data tidak ditemukan"},
				},
			},
			"delete": map[string]interface{}{
				"tags":       []string{spec.Tag},
				"summary":    "Hapus " + spec.DisplayName,
				"parameters": []map[string]interface{}{pkParam},
				"responses": map[string]interface{}{
					"200": map[string]interface{}{"description": spec.DisplayName + " berhasil dihapus"},
					"404": map[string]interface{}{"description": "Data tidak ditemukan"},
				},
			},
		}
	}

	doc := map[string]interface{}{
		"openapi": "3.0.3",
		"info": map[string]interface{}{
			"title":       "Boash Academic System (BAS) REST API",
			"version":     "1.0.0",
			"description": "Dokumentasi interaktif REST API untuk seluruh 17 tabel MySQL 8.4 Boash Academic System.",
		},
		"servers": []map[string]interface{}{
			{"url": "/", "description": "Current server"},
		},
		"paths": paths,
		"components": map[string]interface{}{
			"schemas": schemas,
		},
	}

	response(w, http.StatusOK, doc)
}

const swaggerHTML = `<!DOCTYPE html>
<html lang="id">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title>API-BAS — Swagger UI</title>
  <link rel="stylesheet" href="https://unpkg.com/swagger-ui-dist@5/swagger-ui.css" />
  <style>
    body { margin: 0; background: #F2F5FA; }
    .swagger-ui .topbar { background-color: #182B52; border-bottom: 2px solid #D3A62A; }
    .swagger-ui .topbar .download-url-wrapper { display: none; }
  </style>
</head>
<body>
  <div id="swagger-ui"></div>
  <script src="https://unpkg.com/swagger-ui-dist@5/swagger-ui-bundle.js"></script>
  <script>
    window.onload = function () {
      SwaggerUIBundle({
        url: '/openapi.json',
        dom_id: '#swagger-ui',
        deepLinking: true,
        docExpansion: 'list',
        defaultModelsExpandDepth: 1,
        tryItOutEnabled: true
      });
    };
  </script>
</body>
</html>
`

func SwaggerUI(w http.ResponseWriter, r *http.Request) {
	w.Header().Set("Content-Type", "text/html; charset=utf-8")
	w.WriteHeader(http.StatusOK)
	_, _ = w.Write([]byte(swaggerHTML))
}
