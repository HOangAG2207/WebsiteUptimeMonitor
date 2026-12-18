package prober

import (
	"context"
	"crypto/tls"
	"fmt"
	"io"
	"math"
	"net/http"
	"strings"
	"time"

	"github.com/HOangAG2207/WebsiteUptimeMonitor/internal/domain/entity"
)

const maxBodyReadBytes = 1024 * 1024 // 1 MB

type HTTPProber struct{}

func NewHTTPProber() *HTTPProber {
	return &HTTPProber{}
}

func (p *HTTPProber) Probe(ctx context.Context, monitor *entity.Monitor) entity.ProbeOutcome {
	timeout := time.Duration(monitor.TimeoutSeconds) * time.Second
	if timeout <= 0 {
		timeout = 10 * time.Second
	}

	reqCtx, cancel := context.WithTimeout(ctx, timeout)
	defer cancel()

	method := strings.ToUpper(strings.TrimSpace(monitor.Method))
	if method == "" {
		method = http.MethodGet
	}

	req, err := http.NewRequestWithContext(reqCtx, method, monitor.URL, nil)
	if err != nil {
		return entity.ProbeOutcome{
			Status:       entity.StatusDown,
			ErrorMessage: fmt.Sprintf("invalid request: %v", err),
			CheckedAt:    time.Now().UTC(),
		}
	}
	req.Header.Set("User-Agent", "WebsiteUptimeMonitor/1.0")
	req.Header.Set("Accept", "*/*")

	transport := &http.Transport{
		TLSClientConfig: &tls.Config{
			MinVersion: tls.VersionTLS12,
		},
		DisableKeepAlives: true,
	}
	client := &http.Client{
		Transport: transport,
		Timeout:   timeout,
	}

	start := time.Now()
	resp, err := client.Do(req)
	elapsedMs := int(time.Since(start).Milliseconds())
	checkedAt := time.Now().UTC()

	if err != nil {
		return entity.ProbeOutcome{
			Status:         entity.StatusDown,
			ResponseTimeMs: elapsedMs,
			ErrorMessage:   err.Error(),
			CheckedAt:      checkedAt,
		}
	}
	defer resp.Body.Close()

	outcome := entity.ProbeOutcome{
		Status:         entity.StatusUp,
		StatusCode:     resp.StatusCode,
		ResponseTimeMs: elapsedMs,
		CheckedAt:      checkedAt,
	}

	var reasons []string

	if monitor.ExpectedStatus > 0 {
		if resp.StatusCode != monitor.ExpectedStatus {
			reasons = append(reasons, fmt.Sprintf("expected HTTP %d, got %d", monitor.ExpectedStatus, resp.StatusCode))
		}
	} else if resp.StatusCode < 200 || resp.StatusCode >= 400 {
		reasons = append(reasons, fmt.Sprintf("unexpected HTTP status %d", resp.StatusCode))
	}

	if monitor.CheckSSL && resp.TLS != nil && len(resp.TLS.PeerCertificates) > 0 {
		cert := resp.TLS.PeerCertificates[0]
		expiry := cert.NotAfter.UTC()
		daysLeft := int(math.Floor(time.Until(expiry).Hours() / 24.0))
		sslValid := time.Now().UTC().Before(expiry) && time.Now().UTC().After(cert.NotBefore.UTC())

		outcome.SSLExpiryAt = &expiry
		outcome.SSLDaysLeft = &daysLeft
		outcome.SSLValid = &sslValid
		if cert.Issuer.CommonName != "" {
			outcome.SSLIssuer = cert.Issuer.CommonName
		} else if len(cert.Issuer.Organization) > 0 {
			outcome.SSLIssuer = cert.Issuer.Organization[0]
		}

		if !sslValid {
			reasons = append(reasons, fmt.Sprintf("SSL certificate expired on %s", expiry.Format("2006-01-02")))
		}
	}

	keyword := strings.TrimSpace(monitor.Keyword)
	if keyword != "" {
		bodyBytes, readErr := io.ReadAll(io.LimitReader(resp.Body, maxBodyReadBytes))
		if readErr != nil {
			matched := false
			outcome.KeywordMatched = &matched
			reasons = append(reasons, fmt.Sprintf("failed to read response body: %v", readErr))
		} else {
			matched := strings.Contains(string(bodyBytes), keyword)
			outcome.KeywordMatched = &matched
			if !matched {
				reasons = append(reasons, fmt.Sprintf("keyword %q not found in response", keyword))
			}
		}
	} else {
		_, _ = io.Copy(io.Discard, io.LimitReader(resp.Body, 4096))
	}

	if len(reasons) > 0 {
		outcome.Status = entity.StatusDown
		outcome.ErrorMessage = strings.Join(reasons, "; ")
	}

	return outcome
}
