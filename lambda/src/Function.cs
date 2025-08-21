using Amazon.Lambda.Core;
using Amazon.Lambda.APIGatewayEvents;
using System.Text.Json;

// Assembly attribute to enable the Lambda function's JSON input to be converted into a .NET class.
[assembly: LambdaSerializer(typeof(Amazon.Lambda.Serialization.SystemTextJson.DefaultLambdaJsonSerializer))]

namespace MyLambdaFunction;

public class Function
{
    /// <summary>
    /// A simple function that takes a string and does a ToUpper
    /// </summary>
    /// <param name="input">The event for the Lambda function handler to process.</param>
    /// <param name="context">The ILambdaContext that provides methods for logging and describing the Lambda environment.</param>
    /// <returns></returns>
    public APIGatewayProxyResponse FunctionHandler(APIGatewayProxyRequest request, ILambdaContext context)
    {
        context.Logger.LogInformation($"Received request: {JsonSerializer.Serialize(request)}");

        var response = new APIGatewayProxyResponse
        {
            StatusCode = 200,
            Headers = new Dictionary<string, string>
            {
                { "Content-Type", "application/json" },
                { "Access-Control-Allow-Origin", "*" },
                { "Access-Control-Allow-Methods", "GET, POST, PUT, DELETE, OPTIONS" },
                { "Access-Control-Allow-Headers", "Content-Type, X-Amz-Date, Authorization, X-Api-Key, X-Amz-Security-Token" }
            }
        };

        try
        {
            var method = request.HttpMethod.ToUpper();
            var path = request.Path ?? "/";

            context.Logger.LogInformation($"Processing {method} request to {path}");

            var responseBody = method switch
            {
                "GET" => HandleGetRequest(request, context),
                "POST" => HandlePostRequest(request, context),
                "PUT" => HandlePutRequest(request, context),
                "DELETE" => HandleDeleteRequest(request, context),
                "OPTIONS" => HandleOptionsRequest(request, context),
                _ => new { message = $"Method {method} not supported", timestamp = DateTime.UtcNow }
            };

            response.Body = JsonSerializer.Serialize(responseBody, new JsonSerializerOptions
            {
                PropertyNamingPolicy = JsonNamingPolicy.CamelCase,
                WriteIndented = true
            });
        }
        catch (Exception ex)
        {
            context.Logger.LogError($"Error processing request: {ex.Message}");
            response.StatusCode = 500;
            response.Body = JsonSerializer.Serialize(new
            {
                error = "Internal server error",
                message = ex.Message,
                timestamp = DateTime.UtcNow
            });
        }

        context.Logger.LogInformation($"Returning response: {response.StatusCode}");
        return response;
    }

    private object HandleGetRequest(APIGatewayProxyRequest request, ILambdaContext context)
    {
        var queryParams = request.QueryStringParameters ?? new Dictionary<string, string>();

        return new
        {
            message = "Hello from .NET 8 Lambda!",
            method = "GET",
            path = request.Path,
            queryParameters = queryParams,
            headers = request.Headers?.Select(h => new { key = h.Key, value = h.Value }).ToList(),
            timestamp = DateTime.UtcNow,
            runtime = Environment.Version.ToString(),
            environment = Environment.GetEnvironmentVariable("ENVIRONMENT") ?? "unknown"
        };
    }

    private object HandlePostRequest(APIGatewayProxyRequest request, ILambdaContext context)
    {
        var body = request.Body;
        object? parsedBody = null;

        if (!string.IsNullOrEmpty(body))
        {
            try
            {
                parsedBody = JsonSerializer.Deserialize<object>(body);
            }
            catch (JsonException)
            {
                parsedBody = body; // Return as string if not valid JSON
            }
        }

        return new
        {
            message = "POST request processed successfully",
            method = "POST",
            path = request.Path,
            body = parsedBody,
            contentType = request.Headers.TryGetValue("Content-Type",out string value),
            timestamp = DateTime.UtcNow
        };
    }

    private object HandlePutRequest(APIGatewayProxyRequest request, ILambdaContext context)
    {
        return new
        {
            message = "PUT request processed successfully",
            method = "PUT",
            path = request.Path,
            timestamp = DateTime.UtcNow
        };
    }

    private object HandleDeleteRequest(APIGatewayProxyRequest request, ILambdaContext context)
    {
        return new
        {
            message = "DELETE request processed successfully",
            method = "DELETE",
            path = request.Path,
            timestamp = DateTime.UtcNow
        };
    }

    private object HandleOptionsRequest(APIGatewayProxyRequest request, ILambdaContext context)
    {
        return new
        {
            message = "CORS preflight request handled",
            method = "OPTIONS",
            path = request.Path,
            timestamp = DateTime.UtcNow
        };
    }
}
