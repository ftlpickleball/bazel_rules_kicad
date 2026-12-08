// SPDX-License-Identifier: Apache-2.0

// Package utccheck checks that kicad-cli, run through run_tool, writes its
// time stamps in UTC whatever the host's time zone (TZ=UTC0 in the KiCad
// toolchain).
package utccheck

import (
	"encoding/json"
	"os"
	"path/filepath"
	"strings"
	"testing"
	"time"
)

func TestUTCForms(t *testing.T) {
	for date, want := range map[string]bool{
		"2026-12-08T14:54:25+0000": true,
		"2026-12-08T14:54:25":      true,
		"2026-12-08T09:54:25-0500": false,
		"":                         false,
	} {
		if got := utc(date); got != want {
			t.Errorf("utc(%q) = %v, want %v", date, got, want)
		}
	}
}

func TestReportDateIsUTC(t *testing.T) {
	// ERC_REPORT is relative to the main repository's runfiles directory;
	// a go_test runs in its own package's directory.
	p := filepath.Join(os.Getenv("TEST_SRCDIR"), os.Getenv("TEST_WORKSPACE"), os.Getenv("ERC_REPORT"))
	b, err := os.ReadFile(p)
	if err != nil {
		t.Fatal(err)
	}
	var r struct {
		Date string `json:"date"`
	}
	if err := json.Unmarshal(b, &r); err != nil {
		t.Fatal(err)
	}
	// KiCad 9 writes the offset; KiCad 10 writes local time with none, so
	// for it only a non-UTC offset can fail here.
	if !utc(r.Date) {
		t.Errorf("the ERC report's date is %q; want one in UTC, ending in +0000 or in no offset", r.Date)
	}
}

func utc(date string) bool {
	if strings.HasSuffix(date, "+0000") {
		return true
	}
	_, err := time.Parse("2006-01-02T15:04:05", date)
	return err == nil
}
