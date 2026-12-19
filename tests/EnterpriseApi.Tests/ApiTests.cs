using System.Net;
using System.Net.Http.Json;
using Microsoft.AspNetCore.Mvc.Testing;
using Xunit;

namespace EnterpriseApi.Tests;

public class ApiTests : IClassFixture<WebApplicationFactory<Program>>
{
    private readonly HttpClient _client;
    public ApiTests(WebApplicationFactory<Program> factory) => _client = factory.CreateClient();

    [Fact]
    public async Task Health_endpoint_returns_success()
    {
        var response = await _client.GetAsync("/health");
        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
    }

    [Fact]
    public async Task Environment_endpoint_returns_environment_name()
    {
        var result = await _client.GetFromJsonAsync<EnvironmentResponse>("/api/environment");
        Assert.False(string.IsNullOrWhiteSpace(result?.Environment));
    }

    private sealed record EnvironmentResponse(string Environment);
}
