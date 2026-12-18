package prober

import (
	"context"
	"net/http"
	"net/http/httptest"
	"testing"

	"github.com/HOangAG2207/WebsiteUptimeMonitor/internal/domain/entity"
)

func TestHTTPProberUpAndKeywordMatch(t *testing.T) {
	srv := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		w.WriteHeader(http.StatusOK)
		_, _ = w.Write([]byte("<html><body>Status: HEALTHY_OK</body></html>"))
	}))
	defer srv.Close()

	p := NewHTTPProber()
	m := &entity.Monitor{
		URL:            srv.URL,
		Method:         http.MethodGet,
		ExpectedStatus: 200,
		TimeoutSeconds: 5,
		Keyword:        "HEALTHY_OK",
	}

	res := p.Probe(context.Background(), m)
	if res.Status != entity.StatusUp {
		t.Fatalf("expected status up, got %s (err=%s)", res.Status, res.ErrorMessage)
	}
	if res.StatusCode != 200 {
		t.Fatalf("expected status code 200, got %d", res.StatusCode)
	}
	if res.KeywordMatched == nil || !*res.KeywordMatched {
		t.Fatalf("expected keyword matched true")
	}
}

func TestHTTPProberKeywordMismatchMarksDown(t *testing.T) {
	srv := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		w.WriteHeader(http.StatusOK)
		_, _ = w.Write([]byte("Maintenance page"))
	}))
	defer srv.Close()

	p := NewHTTPProber()
	m := &entity.Monitor{
		URL:            srv.URL,
		Method:         http.MethodGet,
		ExpectedStatus: 200,
		TimeoutSeconds: 5,
		Keyword:        "WELCOME_HOME",
	}

	res := p.Probe(context.Background(), m)
	if res.Status != entity.StatusDown {
		t.Fatalf("expected status down, got %s", res.Status)
	}
	if res.KeywordMatched == nil || *res.KeywordMatched {
		t.Fatalf("expected keyword matched false")
	}
}

func TestHTTPProberStatusCodeMismatchMarksDown(t *testing.T) {
	srv := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		w.WriteHeader(http.StatusServiceUnavailable)
	}))
	defer srv.Close()

	p := NewHTTPProber()
	m := &entity.Monitor{
		URL:            srv.URL,
		Method:         http.MethodGet,
		ExpectedStatus: 200,
		TimeoutSeconds: 5,
	}

	res := p.Probe(context.Background(), m)
	if res.Status != entity.StatusDown {
		t.Fatalf("expected status down, got %s", res.Status)
	}
	if res.StatusCode != 503 {
		t.Fatalf("expected status code 503, got %d", res.StatusCode)
	}
}
