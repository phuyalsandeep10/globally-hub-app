const runtimeConfig = (typeof window !== 'undefined' && window.__APP_CONFIG__) || {};

export const getBaseUrl = () => {
  return runtimeConfig.apiBaseUrl || process.env.REACT_APP_API_BASE_URL || '/api/v1';
};

export const getAppEnv = () => {
  return runtimeConfig.env || process.env.REACT_APP_ENV || process.env.REACT_APP_NODE_ENV || 'development';
};

export const getAppVersion = () => {
  return runtimeConfig.version || process.env.REACT_APP_VERSION || 'local';
};
