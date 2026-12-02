use axum::{body::Body, extract::ConnectInfo, http::{Request, StatusCode}, middleware, response::Response, Router, routing::get};
use std::{net::SocketAddr, time::Duration};
use tower_http::{timeout::TimeoutLayer, trace::TraceLayer};
use tracing::Level;

use crate::{error::AppError, handlers, model::ApiState};

pub fn api_router(state: ApiState) -> Router {
    Router::new()
        .route("/xn/{xn}", get(handlers::get_pacs_xn))
        .route("/thumbnail", get(handlers::get_pacs_thumbnail))
        .route("/image", get(handlers::get_pacs_image))
        .with_state(state)
        .layer(TimeoutLayer::with_status_code(StatusCode::REQUEST_TIMEOUT, Duration::from_secs(30)))
        .layer(middleware::from_fn(log_middleware))
        .layer(
            TraceLayer::new_for_http().make_span_with(|request: &Request<Body>| {
                // use span at ERROR (lowest) level to always show `request` on any filter level
                tracing::span!(
                    Level::ERROR,
                    "request",
                    method = tracing::field::display(request.method()),
                    uri = tracing::field::display(request.uri()),
                    version = tracing::field::debug(request.version()),
                    request_id = tracing::field::display(ulid::Ulid::generate()),
                )
            }),
        )
}

/// logging response
async fn log_middleware(ConnectInfo(socket_addr): ConnectInfo<SocketAddr>, request: Request<Body>, next: middleware::Next) -> Response {
    let req_error_opt = request
        .extensions()
        .get::<AppError>()
        .map(|e| e.string_inline());

    // END REQUEST
    let response = next.run(request).await;
    // START RESPONSE

    let status = response.status();

    let resp_error_opt = response
        .extensions()
        .get::<AppError>()
        .map(|e| e.string_inline());
    let error_opt = req_error_opt.or(resp_error_opt);

    if let Some(error) = &error_opt {
        tracing::error!(
            "error handling request from {} with status {} : {}",
            socket_addr,
            status,
            error
        );
    } else {
        tracing::info!("handling request from {} with status {}", socket_addr, status);
    }

    response
}
