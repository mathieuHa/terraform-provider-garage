package provider

import (
	"context"
	"os"
	"testing"

	"github.com/hashicorp/terraform-plugin-framework/diag"
	"github.com/hashicorp/terraform-plugin-framework/providerserver"
	"github.com/hashicorp/terraform-plugin-go/tfprotov6"
	"github.com/mathieuHa/terraform-provider-garage/internal/client"
)

var t0 = context.Background()

var testAccProviders = map[string]func() (tfprotov6.ProviderServer, error){
	"garage": providerserver.NewProtocol6WithError(New("test")()),
}

func testAccPreCheck(t *testing.T) {
	t.Helper()
	for _, env := range []string{"GARAGE_ENDPOINT", "GARAGE_TOKEN"} {
		if os.Getenv(env) == "" {
			t.Fatalf("%s must be set for acceptance tests (see scripts/testacc-garage.sh)", env)
		}
	}
}

func testClient() *client.Client {
	return client.New(os.Getenv("GARAGE_ENDPOINT"), os.Getenv("GARAGE_TOKEN"), "acctest", nil)
}

func TestCheckEndpoint(t *testing.T) {
	for _, tc := range []struct {
		endpoint        string
		errors, warning bool
	}{
		{"http://127.0.0.1:3903", false, false},
		{"http://localhost:3903", false, false},
		{"http://[::1]:3903", false, false},
		{"https://garage.example.com:3903", false, false},
		{"http://garage.example.com:3903", false, true},
		{"http://10.0.0.5:3903", false, true},
		{"garage.example.com:3903", true, false},
		{"ftp://garage.example.com", true, false},
	} {
		var diags diag.Diagnostics
		checkEndpoint(tc.endpoint, &diags)
		if diags.HasError() != tc.errors || (diags.WarningsCount() > 0) != tc.warning {
			t.Errorf("%s: unexpected diagnostics %v", tc.endpoint, diags)
		}
	}
}
