// Independently written, based on field names observed in the supplied capture.
export interface SearchResult {
  title: string;
  url: string;
  snippet?: string;
  site_name?: string;
  cite_index?: number | null;
}

export interface Fragment {
  id: number;
  type: string;
  content: string;
  elapsed_secs?: number | null;
  status?: string;
  results?: SearchResult[];
  result?: SearchResult;
  references?: Object[];
  reference?: Object | null;
  stage_id?: number;
}

export interface WebMessage {
  message_id: number;
  parent_id: number | null;
  role: string;
  status: string;
  fragments: Fragment[];
  thinking_enabled?: boolean;
  search_enabled?: boolean;
  accumulated_token_usage?: number;
  has_pending_fragment?: boolean;
  conversation_mode?: string;
  quasi_status?: string;
  usage_breakdown?: Object | null;
}

export interface WebSession {
  id: string;
  title: string | null;
  model_type: string;
  pinned: boolean;
  updated_at: number;
  current_message_id?: number | null;
}

export interface AccountProfile {
  name?: string;
  picture?: string;
  provider?: string;
}

export interface WebUser {
  id: string;
  id_profile?: AccountProfile | null;
}

export interface SessionPage {
  chat_sessions: WebSession[];
  has_more: boolean;
}

export interface SessionHistory {
  chat_session: WebSession;
  chat_messages: WebMessage[];
}
