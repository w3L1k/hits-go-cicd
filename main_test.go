package main

import (
	"encoding/json"
	"net/http/httptest"
	"strings"
	"testing"
)

func TestVersion(t *testing.T) {
	w := httptest.NewRecorder()
	routes().ServeHTTP(w, httptest.NewRequest("GET", "/version", nil))
	if w.Code != 200 || w.Body.String() != version {
		t.Fatalf("version response: %d %q", w.Code, w.Body.String())
	}
}

func TestRejectInvalidInputBeforeDB(t *testing.T) {
	for _, tc := range []struct {
		method, path, body string
		status             int
	}{
		{"GET", "/notes/abc", "", 400},
		{"DELETE", "/notes/0", "", 400},
		{"PUT", "/notes/-1", "{}", 400},
		{"GET", "/notes/9223372036854775808", "", 400},
		{"POST", "/notes", "{", 400},
		{"POST", "/notes", `{"title":123}`, 400},
		{"PATCH", "/notes/1", "", 405},
		{"GET", "/unknown", "", 404},
	} {
		t.Run(tc.method+tc.path, func(t *testing.T) {
			w := httptest.NewRecorder()
			routes().ServeHTTP(w, httptest.NewRequest(tc.method, tc.path, strings.NewReader(tc.body)))
			if w.Code != tc.status {
				t.Fatalf("status %d, want %d", w.Code, tc.status)
			}
			if tc.status == 400 {
				var msg struct {
					Status  *bool
					Message string
				}
				if w.Result().Header.Get("Content-Type") != "application/json" || json.Unmarshal(w.Body.Bytes(), &msg) != nil || msg.Status == nil || *msg.Status || msg.Message == "" {
					t.Errorf("invalid error response: %s", w.Body)
				}
			}
		})
	}
}
