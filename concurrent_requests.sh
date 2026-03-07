#!/bin/bash

# Configuration
BASE_URL="https://domain.com"
JWT_TOKEN="<redacted>"
ENDPOINT="/endpoint"
CONCURRENT_REQUESTS=10

# Sample request body (modify as needed)
REQUEST_BODY='
'

# Function to make a single request
make_request() {
    local request_id=$1
    echo "Starting request #$request_id"

    response=$(curl -s -w "\n%{http_code}" -X PUT \
        "${BASE_URL}${ENDPOINT}" \
        -H "Authorization: Bearer ${JWT_TOKEN}" \
        -H "Content-Type: application/json" \
        -d "${REQUEST_BODY}")

    http_code=$(echo "$response" | tail -n1)
    body=$(echo "$response" | sed '$d')

    echo "Request #$request_id completed with status: $http_code"
    echo "Response body: $body"
}

# Export function and variables for parallel execution
export -f make_request
export BASE_URL JWT_TOKEN ENDPOINT REQUEST_BODY

# Run multiple requests in parallel
echo "Starting $CONCURRENT_REQUESTS concurrent requests..."
for i in $(seq 1 $CONCURRENT_REQUESTS); do
    make_request $i &
done

# Wait for all background jobs to complete
wait

echo "All requests completed!"
