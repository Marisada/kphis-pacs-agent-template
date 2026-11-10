use serde_derive::{Deserialize, Serialize};
use time::PrimitiveDateTime;

#[derive(Clone)]
pub struct ApiState {}

impl ApiState {
    pub fn new() -> Self {
        Self {}
    }
}

#[derive(Clone, Debug, Default, Deserialize, Serialize)]
pub struct PacsParams {
    pub file_path: Option<String>,
    pub study_uid: Option<String>,
    pub series_uid: Option<String>,
    pub object_uid: Option<String>,
}

#[derive(Clone, Debug, Deserialize, Serialize)]
pub struct PacsXnData {
    pub fname: String,
    pub lname: String,
    pub mname: String,
    pub sname: String,
    pub birth: Option<PrimitiveDateTime>,
    /// xn
    pub ext_id: String,
    /// M or F
    pub gender: String,
    pub study_uid: Option<String>,
    pub images: Vec<PacsImageData>,
}

#[derive(Clone, Debug, Deserialize, Serialize)]
pub struct PacsImageData {
    pub study_uid: String,
    pub series_uid: String,
    pub object_uid: String,
    pub series_datetime: Option<PrimitiveDateTime>,
    pub label: Option<String>,
    pub file_path: String,
}
