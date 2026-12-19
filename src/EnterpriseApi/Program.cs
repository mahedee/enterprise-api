var builder = WebApplication.CreateBuilder(args);

builder.Services.AddHealthChecks();

var app = builder.Build();

app.MapGet("/", (IHostEnvironment environment) =>
    Results.Ok(new
    {
        application = "EnterpriseApi",
        environment = environment.EnvironmentName,
        status = "running"
    }));

app.MapHealthChecks("/health");

app.MapGet("/api/environment",
    (IHostEnvironment environment) =>
        Results.Ok(new
        {
            environment = environment.EnvironmentName
        }));

app.MapGet("/api/version", () =>
    Results.Ok(new
    {
        version = typeof(Program).Assembly
            .GetName().Version?.ToString() ?? "unknown",
        commit = Environment.GetEnvironmentVariable("GIT_COMMIT")
            ?? "local"
    }));

app.Run();

public partial class Program;