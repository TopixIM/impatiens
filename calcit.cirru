
{}
  :about "|Machine-generated snapshot. Do not edit directly — changes will be overwritten. Use `calcit query` to inspect and `calcit edit`/`calcit tree` to modify. Run `calcit docs agents --contract` before mutations; use `--full` for first orientation or changed contract digest. Manual edits must follow format and schema conventions, then run `calcit edit format`."
  :package |app
  :entries $ {}
    :default $ {} (:init-fn 'app.client/main!) (:mode :js) (:reload-fn 'app.client/reload!) (:target :browser)
      :modules $ [] |respo.calcit/ |recollect/ |respo-ui.calcit/ |ws-edn.calcit/ |cumulo-util.calcit/ |respo-message.calcit/ |cumulo-reel.calcit/ |respo-markdown.calcit/ |js-ffi/
      :type-slots $ {} $ :dispatch-op 'app.schema/ClientOp
    :server $ {} (:init-fn 'app.server/main!) (:mode :native) (:reload-fn 'app.server/reload!) (:target :native)
      :modules $ [] |recollect/ |cumulo-util.calcit/ |cumulo-reel.calcit/ |calcit.std/ |calcit-wss/
  :files $ {}
    'app.browser $ %{} 'FileEntry
      :defs $ {} $ 'event-value
        %{} 'CodeEntry
          :code $ quote $ defn event-value (event) (respo.core/event-value event)
          :schema $ quote $ Fn respo.schema/RespoEvent (-> String)
      :ns $ %{} 'NsEntry $ :code
        quote $ ns app.browser $ :require (js-ffi.browser :as browser) (js-ffi.shared :as host)
    'app.client $ %{} 'FileEntry
      :defs $ {}
        '*drafts $ %{} 'CodeEntry
          :code $ quote $ defref *drafts
            schema/Drafts :login (schema/LoginState :username | :password |) :chatroom $ schema/DraftState :draft |
          :schema $ quote $ Ref schema/Drafts
        '*store $ %{} 'CodeEntry
          :code $ quote $ defref *store None
          :schema $ quote $ Ref (Option schema/Store)
        'connect! $ %{} 'CodeEntry
          :code $ quote $ defn connect! () (reset! *store None) (render-app!)
            let
                opened $ fn (event) (simulate-login!) &unit
                closed $ fn (event) (reset! *store None) (render-app!) (host/console-error! |Lost-connection) &unit
              ws-edn.client/ws-connect-typed! (connection-url)
                ws-edn.client/ClientConfig :retry-base-ms None :retry-max-ms None :retry-jitter None :heartbeat-timeout-ms None :class-mapper $ {}
                ws-edn.client/ClientCallbacks :on-open (Some opened) :on-close (Some closed) :on-error None :on-data $ Some on-server-data
            , &unit
          :schema $ quote $ Fn (-> Unit) (:features :io :state)
        'connection-url $ %{} 'CodeEntry
          :code $ quote $ defn connection-url ()
            let
                location $ browser/location-host
                query $ host/search-params-create $ .-search location
                server-host $ .unwrap-or (host/search-params-get query |host) (.-hostname location)
                server-port $ .unwrap-or (host/search-params-get query |port)
                  str $ :port config/site
              str |ws:// server-host |: server-port
          :schema $ quote $ Fn (-> String) (:features :js-ffi)
        'dispatch! $ %{} 'CodeEntry
          :code $ quote $ defn dispatch! (action)
            match action
              (app.schema/DraftOp local)
                match local
                  (:login state)
                    do
                      reset! *drafts $ assoc @*drafts :login state
                      render-app!
                  (:chatroom state)
                    do
                      reset! *drafts $ assoc @*drafts :chatroom state
                      render-app!
              (app.schema/Op remote)
                match remote
                  (:effect/connect) (connect!)
                  _ $ send-op! remote
            , &unit
          :schema $ quote $ Fn *dispatch-op (-> Unit) (:features :io :state)
        'hud-notify! $ %{} 'CodeEntry
          :code $ quote $ defn hud-notify! (kind message)
            let
                notify! $ js-cast hud! $ Fn String (JsNullish String) (-> Unit) (:features :js-ffi)
              notify! kind message
            , &unit
          :schema $ quote $ Fn String (JsNullish String) (-> Unit) (:features :js-ffi)
        'main! $ %{} 'CodeEntry
          :code $ quote $ defn main! ()
            println "|Running mode:" $ if config/dev? |dev |release
            render-app!
            connect!
            on-page-touch $ fn () $ match @*store
              (:none) (connect!)
              (:some store) &unit
            , &unit
          :schema $ quote $ Fn (-> Unit) (:features :io :state)
        'mount-target $ %{} 'CodeEntry
          :code $ quote $ defn mount-target ()
            .unwrap $ dom/query-selector |.app
          :schema $ quote $ Fn (-> respo.dom/DomElement)
        'on-server-data $ %{} 'CodeEntry
          :code $ quote $ defn on-server-data (data)
            match (schema/apply-server-patch @*store data)
              (:ok next-store)
                do (reset! *store next-store) (render-app!)
              (:err error)
                do
                  host/console-error! $ str |Rejected-server-patch: error
                  hud-notify! |error error
            , &unit
          :schema $ quote $ Fn EdnValue (-> Unit) (:features :io :js-ffi :state)
        'reload! $ %{} 'CodeEntry
          :code $ quote $ defn reload! ()
            if
              or (js-present? client-errors) (js-present? server-errors)
              hud-notify! |error $ str client-errors &newline server-errors
              do (hud-notify! |inactive nil) (clear-cache!) (render-app!) (println |Code-updated)
            , &unit
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'render-app! $ %{} 'CodeEntry
          :code $ quote $ defn render-app! ()
            render-with! (mount-target)
              fn () $ comp-container @*drafts @*store
              , dispatch!
          :schema $ quote $ Fn (-> Unit) (:features :io :state)
        'send-op! $ %{} 'CodeEntry
          :code $ quote $ defn send-op! (op)
            ws-send! $ schema/encode-op op
            , &unit
          :schema $ quote $ Fn schema/Op (-> Unit) (:features :io :js-ffi :state)
        'simulate-login! $ %{} 'CodeEntry
          :code $ quote $ defn simulate-login! ()
            match
              browser/storage-get $ :storage-key config/site
              (:none) &unit
              (:some content)
                match
                  try-parse-cirru-edn-as content $ Tuple String String
                  (:ok pair)
                    let[] (username password) pair $ send-op! $ schema/Op :user/log-in (schema/Credentials :username username :password password)
                  (:err error)
                    host/console-error! $ str |Invalid-saved-login: error
            , &unit
          :schema $ quote $ Fn (-> Unit) (:features :io :state)
      :ns $ %{} 'NsEntry $ :code
        quote $ ns app.client $ :require
          respo.core :refer $ render-with! clear-cache!
          respo.ffi.browser :as dom
          app.comp.container :refer $ comp-container
          app.schema :as schema
          app.config :as config
          ws-edn.client :refer $ ws-connect! ws-send!
          cumulo-util.core :refer $ on-page-touch
          js-ffi.browser :as browser
          js-ffi.shared :as host
          |bottom-tip :default hud!
          |./calcit.build-errors :default client-errors
          |../js-out/calcit.build-errors :default server-errors
    'app.comp.chatroom $ %{} 'FileEntry
      :defs $ {}
        'chunk-clear-tool $ %{} 'CodeEntry
          :code $ quote $ def chunk-clear-tool
            div
              {} $ :style ui/row-parted
              span $ {}
              span $ {}
                :style $ {}
                  :color $ hsl 100 80 35
                  :font-family ui/font-fancy
                  :cursor :pointer
                  :font-size 12
                :inner-text "|阅后即焚"
                :on-click $ fn (e d!)
                  fn-type $ Fn respo.schema/RespoEvent
                    Fn app.schema/ClientOp $ -> Unit
                    -> Unit
                  d! $ app.schema/Op :message/clear
          :schema $ quote respo.schema/Element
        'chunk-no-message $ %{} 'CodeEntry
          :code $ quote $ def chunk-no-message
            <> "|No messages yet..." $ {} (:font-family ui/font-fancy) (:font-weight 300) (:font-size 32)
              :color $ hsl 0 0 60
              :margin-bottom 8
          :schema $ quote respo.schema/Element
        'comp-chatroom $ %{} 'CodeEntry
          :code $ quote $ defcomp comp-chatroom (state router-data user-id)
            let
                message-dict $ :messages router-data
                user-dict $ :users router-data
              div
                {} $ :style $ merge ui/flex ui/column
                  {} (:padding 16) (:width 720)
                    :border $ str "|1px solid " $ hsl 0 0 96
                    :border-width "|0 1px 0 1px"
                    :background-color :white
                if (empty? message-dict) (assert-type chunk-no-message respo.schema/ChildNode)
                  assert-type (comp-message-list message-dict user-dict user-id) respo.schema/ChildNode
                div
                  {} $ :style ui/row
                  input $ {}
                    :style $ merge ui/textarea ui/flex $ {} (:height 32) (:line-height |32px)
                    :placeholder |Message
                    :value $ :draft state
                    :on-input $ fn (e d!)
                      fn-type $ Fn respo.schema/RespoEvent
                        Fn app.schema/ClientOp $ -> Unit
                        -> Unit
                      d! $ app.schema/DraftOp :chatroom $ assoc state :draft (adapter/event-value e)
                    :on-keydown $ fn (e d!)
                      fn-type $ Fn respo.schema/RespoEvent
                        Fn app.schema/ClientOp $ -> Unit
                        -> Unit
                      if
                        = |Enter $ :key $ respo.core/keyboard-info e
                        do
                          d! $ app.schema/Op :message/send $ :draft state
                          d! $ app.schema/DraftOp :chatroom $ assoc state :draft |
                      , &unit
                  space-x 8
                  button
                    {} (:style style/button)
                      :on-click $ fn (e d!)
                        fn-type $ Fn respo.schema/RespoEvent
                          Fn app.schema/ClientOp $ -> Unit
                          -> Unit
                        d! $ app.schema/Op :message/send $ :draft state
                        d! $ app.schema/DraftOp :chatroom $ assoc state :draft |
                    <> |Send
          :schema $ quote $ Fn app.schema/DraftState app.schema/ChatroomData (Option String) (-> respo.schema/Component)
        'comp-message $ %{} 'CodeEntry
          :code $ quote $ defcomp comp-message (message username mine? followed?)
            div
              {} $ :style $ merge ui/row
                {} $ :align-items :center
                if mine?
                  {} $ :color $ hsl 0 0 70
                  {}
              div
                {} $ :style $ {} (:width 72) (:white-space :nowrap) (:overflow :hidden) (:text-overflow :ellipsis) (:flex-shrink 0) (:text-align :right)
                if followed? None $ Some $ <> (str username |:)
              space-x 8
              <> (:text message) ui/flex
              space-x 8
              <>
                format-message-time $ :time message
                {}
                  :color $ hsl 0 0 80
                  :font-size 10
                  :vertical-align :middle
          :schema $ quote $ Fn app.schema/ChatMessage String Bool Bool (-> respo.schema/Component)
        'comp-message-list $ %{} 'CodeEntry
          :code $ quote $ defcomp comp-message-list (message-dict user-dict user-id)
            let
                messages $ sort
                  map-list-kv message-dict $ fn (id message) message
                  fn (a b)
                    &compare (:time a) (:time b)
              div
                {} $ :style $ merge ui/flex
                  {} (:overflow :auto) (:padding-bottom 160)
                list-> ({})
                  map-indexed messages $ fn (idx message)
                    let
                        author-id $ :user-id message
                        username $ match author-id
                          (:none) |
                          (:some id)
                            match (get user-dict id)
                              (:none) |
                              (:some user) (:name user)
                        followed? $ if (> idx 0)
                          = author-id $ :user-id $ .unwrap
                            nth messages $ dec idx
                          , false
                      [] (:id message)
                        comp-message message username (= user-id author-id) followed?
                , chunk-clear-tool
          :schema $ quote $ Fn (Map String app.schema/ChatMessage) (Map String app.schema/UserView) (Option String) (-> respo.schema/Component)
        'format-message-time $ %{} 'CodeEntry
          :code $ quote $ defn format-message-time (time) (raise "|JavaScript-only Luxon adapter")
          :ffi $ {} (:target :browser)
            :js $ {}
              :inline "|(time) => { const date = luxon.DateTime.fromMillis(time); return date.toFormat(luxon.DateTime.local().hasSame(date, 'day') ? 'HH:mm' : 'MM-dd HH:mm'); }"
              :modules $ {} $ :luxon |luxon
          :schema $ quote $ Fn Number (-> String) (:features :js-ffi)
      :ns $ %{} 'NsEntry $ :code
        quote $ ns app.comp.chatroom $ :require
          respo-ui.core :refer $ hsl
          respo-ui.core :as ui
          respo.core :refer $ defcomp list-> <> span div input button
          respo.comp.space :refer $ space-x
          app.style :as style
          app.browser :as adapter
    'app.comp.container $ %{} 'FileEntry
      :defs $ {}
        'comp-container $ %{} 'CodeEntry
          :code $ quote $ defcomp comp-container (drafts maybe-store)
            match maybe-store
              (:none)
                div ({}) (comp-offline)
              (:some store)
                div
                  {} $ :style $ merge ui/global ui/fullscreen ui/center
                    {} $ :background-color $ hsl 0 0 94
                  comp-header $ :logged-in? store
                  match (:user store)
                    (:none)
                      assert-type
                        comp-login $ :login drafts
                        , respo.schema/ChildNode
                    (:some user)
                      match (:router store)
                        (:none)
                          assert-type (<> "|Missing route") respo.schema/ChildNode
                        (:some router)
                          match (:name router)
                            :profile $ assert-type (comp-profile user) respo.schema/ChildNode
                            :chatroom $ assert-type
                              comp-chatroom (:chatroom drafts) (:data router)
                                :user-id $ :session store
                              , respo.schema/ChildNode
                            _ $ assert-type
                              <> $ str "|Unknown route: " $ :name router
                              , respo.schema/ChildNode
                  comp-messages
                    filter-map-kv
                      :messages $ :session store
                      fn (id message)
                        MapEntryDecision :keep id $ {}
                          :id $ :id message
                          :text $ :text message
                    {}
                    fn (info d!)
                      d! $ app.schema/Op :session/remove-message $ decode-map-as
                        .unwrap $ get info :id
                        , 'String
                  title $ {} $ :inner-text (:title config/site)
                  if dev?
                    Some $ comp-dev-reel $ :reel-length store
                    , None
                  if dev?
                    Some $ comp-inspect |Router (:user store) style-debugger
                    , None
          :schema $ quote $ Fn app.schema/Drafts (Option app.schema/Store) (-> respo.schema/Component) (:features :state)
        'comp-dev-reel $ %{} 'CodeEntry
          :code $ quote $ defcomp comp-dev-reel (size)
            div
              {} $ :class-name css-reel
              <> $ str "|Length: " size
              space-x 8
              span $ {} (:inner-text |Reset) (:class-name css-click)
                :on-click $ fn (_event d!)
                  fn-type $ Fn respo.schema/RespoEvent
                    Fn app.schema/ClientOp $ -> Unit
                    -> Unit
                  d! $ app.schema/Op :reel/reset
              space-x 8
              span $ {} (:inner-text |Merge) (:class-name css-click)
                :on-click $ fn (_event d!)
                  fn-type $ Fn respo.schema/RespoEvent
                    Fn app.schema/ClientOp $ -> Unit
                    -> Unit
                  d! $ app.schema/Op :reel/merge
              space-x 8
              span $ {} (:inner-text |Persist) (:class-name css-click)
                :on-click $ fn (_event d!)
                  fn-type $ Fn respo.schema/RespoEvent
                    Fn app.schema/ClientOp $ -> Unit
                    -> Unit
                  d! $ app.schema/Op :effect/persist
          :schema $ quote $ Fn Number (-> respo.schema/Component)
        'comp-offline $ %{} 'CodeEntry
          :code $ quote $ defcomp comp-offline ()
            div
              {} $ :style $ merge ui/global ui/fullscreen ui/center
              span
                {}
                  :style $ {} $ :cursor :pointer
                  :on-click $ fn (e d!)
                    fn-type $ Fn respo.schema/RespoEvent
                      Fn app.schema/ClientOp $ -> Unit
                      -> Unit
                    d! $ app.schema/Op :effect/connect
                <> "|No connection!" style-alert
          :schema $ quote $ Fn (-> respo.schema/Component)
        'style-alert $ %{} 'CodeEntry
          :code $ quote $ def style-alert
            {} (:font-family "|Josefin Sans") (:font-weight 100) (:font-size 40)
          :schema $ quote $ Map Tag respo.schema/CssValue
        'style-body $ %{} 'CodeEntry
          :code $ quote $ def style-body
            {} $ :padding "|8px 16px"
          :schema $ quote $ Map Tag String
        'style-debugger $ %{} 'CodeEntry
          :code $ quote $ def style-debugger
            {} (:bottom 0) (:left 0) (:max-width |100%)
          :schema $ quote $ Map Tag respo.schema/CssValue
      :ns $ %{} 'NsEntry $ :code
        quote $ ns app.comp.container $ :require
          respo-ui.core :refer $ hsl
          respo-ui.core :as ui
          respo.core :refer $ defcomp <> div span button title
          respo.comp.inspect :refer $ comp-inspect
          respo.comp.space :refer $ space-x
          app.comp.header :refer $ comp-header
          app.comp.profile :refer $ comp-profile
          app.comp.login :refer $ comp-login
          respo-message.comp.messages :refer $ comp-messages
          cumulo-reel.comp.reel :refer $ css-reel css-click
          app.comp.chatroom :refer $ comp-chatroom
          app.config :refer $ dev?
          app.config :as config
    'app.comp.header $ %{} 'FileEntry
      :defs $ {}
        'comp-header $ %{} 'CodeEntry
          :code $ quote $ defcomp comp-header (logged-in?)
            div
              {} $ :style $ merge ui/row-center style-header
              div
                {} (:on-click on-home) (:style style-logo)
                <> |Impatiens
              div
                {} (:style style-pointer) (:on-click on-profile)
                <> $ if logged-in? |Me |Guest
          :schema $ quote $ Fn Bool (-> respo.schema/Component)
        'on-home $ %{} 'CodeEntry
          :code $ quote $ defn on-home (e dispatch!)
            dispatch! $ app.schema/Op :router/change $ assoc schema/router :name :chatroom
          :schema $ quote $ Fn respo.schema/RespoEvent
            Fn schema/ClientOp $ -> Unit
            -> Unit
        'on-profile $ %{} 'CodeEntry
          :code $ quote $ defn on-profile (e dispatch!)
            dispatch! $ app.schema/Op :router/change $ assoc schema/router :name :profile
          :schema $ quote $ Fn respo.schema/RespoEvent
            Fn schema/ClientOp $ -> Unit
            -> Unit
        'style-header $ %{} 'CodeEntry
          :code $ quote $ def style-header
            {} (:height 28) (:justify-content :space-between) (:padding "|0 16px") (:font-size 14) (:flex-shrink 0)
              :border-bottom $ str "|1px solid " $ hsl 0 0 0
              :width |100%
              :background-color :white
              :font-family ui/font-fancy
          :schema $ quote $ Map Tag respo-ui.schema/StyleValue
        'style-logo $ %{} 'CodeEntry
          :code $ quote $ def style-logo
            {} $ :cursor :pointer
          :schema $ quote $ Map Tag Tag
        'style-pointer $ %{} 'CodeEntry
          :code $ quote $ def style-pointer
            {} $ :cursor |pointer
          :schema $ quote $ Map Tag String
      :ns $ %{} 'NsEntry $ :code
        quote $ ns app.comp.header $ :require
          respo-ui.core :refer $ hsl
          respo-ui.core :as ui
          respo.core :refer $ defcomp <> span div
          app.schema :as schema
          app.browser :as adapter
    'app.comp.login $ %{} 'FileEntry
      :defs $ {}
        'comp-login $ %{} 'CodeEntry
          :code $ quote $ defcomp comp-login (state)
            div
              {} $ :style $ merge ui/flex ui/center
              div
                {} $ :style $ {} (:font-size 40) (:margin-bottom 20) (:font-weight 100) (:font-family ui/font-fancy)
                comp-md-block "|Impatiens is a tiny chatroom." $ {}
              div
                {} $ :style $ {}
                div ({})
                  input $ {} (:placeholder |Username)
                    :value $ :username state
                    :style ui/input
                    :on-input $ fn (e d!)
                      fn-type $ Fn respo.schema/RespoEvent
                        Fn app.schema/ClientOp $ -> Unit
                        -> Unit
                      d! $ app.schema/DraftOp :login $ assoc state :username (adapter/event-value e)
              space-y 8
              div
                {} $ :style $ {}
                button $ {} (:inner-text "|Sign up")
                  :style $ merge style/button
                  :on-click $ on-submit (:username state) (:password state) true
                space-x 8
                button $ {} (:inner-text "|Sign in")
                  :style $ merge style/button
                  :on-click $ on-submit (:username state) (:password state) false
          :schema $ quote $ Fn app.schema/LoginState (-> respo.schema/Component) (:features :state)
        'on-submit $ %{} 'CodeEntry
          :code $ quote $ defn on-submit (username password signup?)
            fn (event dispatch!)
              let
                  credentials $ app.schema/Credentials :username username :password password
                dispatch! $ if signup? (app.schema/Op :user/sign-up credentials) (app.schema/Op :user/log-in credentials)
              browser/storage-set! (:storage-key config/site)
                format-cirru-edn $ [] username password
          :schema $ quote $ Fn String String Bool
            -> $ Fn respo.schema/RespoEvent
              Fn app.schema/ClientOp $ -> Unit
              -> Unit
      :ns $ %{} 'NsEntry $ :code
        quote $ ns app.comp.login $ :require
          respo.core :refer $ defcomp <> div input button span
          respo.comp.space :refer $ space-x space-y
          respo.comp.inspect :refer $ comp-inspect
          respo-ui.core :as ui
          respo-md.comp.md :refer $ comp-md-block
          app.style :as style
          app.browser :as adapter
          app.config :as config
          js-ffi.browser :as browser
    'app.comp.profile $ %{} 'FileEntry
      :defs $ {}
        'comp-profile $ %{} 'CodeEntry
          :code $ quote $ defcomp comp-profile (user)
            div
              {} $ :style $ merge ui/flex
                {} $ :padding 16
              div ({})
                <> $ str "|Hello! " $ :name user
              space-y 40
              div ({})
                button
                  {} (:style style/button) (:on-click on-log-out)
                  <> "|Log out"
          :schema $ quote $ Fn schema/UserView (-> respo.schema/Component)
        'on-log-out $ %{} 'CodeEntry
          :code $ quote $ defn on-log-out (e dispatch!)
            dispatch! $ app.schema/Op :user/log-out
            browser/storage-remove! $ :storage-key config/site
          :schema $ quote $ Fn respo.schema/RespoEvent
            Fn schema/ClientOp $ -> Unit
            -> Unit
        'style-trigger $ %{} 'CodeEntry
          :code $ quote $ def style-trigger
            {} (:font-size 14) (:cursor :pointer)
              :background-color $ hsl 200 80 50
              :color :white
              :padding "|0 8px"
          :schema $ quote $ Map Tag respo.schema/CssValue
      :ns $ %{} 'NsEntry $ :code
        quote $ ns app.comp.profile $ :require
          respo-ui.core :refer $ hsl
          app.schema :as schema
          respo-ui.core :as ui
          respo.core :refer $ defcomp <> span button div a
          respo.comp.space :refer $ space-y
          app.style :as style
          app.browser :as adapter
          app.config :as config
          js-ffi.browser :as browser
    'app.config $ %{} 'FileEntry
      :defs $ {}
        'dev? $ %{} 'CodeEntry
          :code $ quote $ def dev?
            = |dev $ .unwrap-or (get-env |mode) |release
          :schema $ quote Bool
        'site $ %{} 'CodeEntry
          :code $ quote $ def site
            schema/Site :storage-key |impatiens :storage-file |impatiens.cirru :port 11001 :title |Impatiens :icon |http://cdn.tiye.me/logo/impatiens.png :dev-ui |http://localhost:8100/main.css :release-ui |http://cdn.tiye.me/favored-fonts/main.css :cdn-url |http://cdn.tiye.me/impatiens/ :cdn-folder |tiye.me:cdn/impatiens :upload-folder |tiye.me:repo/TopixIM/impatiens/ :server-folder |tiye.me:servers/impatiens :theme |#eeeeff
          :schema $ quote schema/Site
      :ns $ %{} 'NsEntry $ :code
        quote $ ns app.config $ :require (app.schema :as schema)
    'app.schema $ %{} 'FileEntry
      :defs $ {}
        'ChatMessage $ %{} 'CodeEntry
          :code $ quote $ defstruct ChatMessage (:id String) (:text String) (:time Number)
            :user-id $ Option String
          :schema $ quote StructDef
        'ChatroomData $ %{} 'CodeEntry
          :code $ quote $ defstruct ChatroomData
            :users $ Map String app.schema/UserView
            :messages $ Map String app.schema/ChatMessage
          :schema $ quote StructDef
        'ClientOp $ %{} 'CodeEntry
          :code $ quote $ defunion ClientOp Op DraftOp
          :schema $ quote UnionDef
        'Credentials $ %{} 'CodeEntry
          :code $ quote $ defstruct Credentials (:username String) (:password String)
          :schema $ quote StructDef
        'Db $ %{} 'CodeEntry
          :code $ quote $ defstruct Db
            :sessions $ Map Number app.schema/Session
            :users $ Map String app.schema/User
            :messages $ Map String app.schema/ChatMessage
          :schema $ quote StructDef
        'DraftOp $ %{} 'CodeEntry
          :code $ quote $ defenum DraftOp (:login app.schema/LoginState) (:chatroom app.schema/DraftState)
          :schema $ quote EnumDef
        'DraftState $ %{} 'CodeEntry
          :code $ quote $ defstruct DraftState (:draft String)
          :schema $ quote StructDef
        'Drafts $ %{} 'CodeEntry
          :code $ quote $ defstruct Drafts (:login app.schema/LoginState) (:chatroom app.schema/DraftState)
          :schema $ quote StructDef
        'LoginState $ %{} 'CodeEntry
          :code $ quote $ defstruct LoginState (:username String) (:password String)
          :schema $ quote StructDef
        'Message $ %{} 'CodeEntry
          :code $ quote $ defstruct Message (:id String) (:text String)
          :schema $ quote StructDef
        'Op $ %{} 'CodeEntry
          :code $ quote $ defenum Op (:session/connect) (:session/disconnect) (:session/remove-message String) (:user/log-in app.schema/Credentials) (:user/sign-up app.schema/Credentials) (:user/log-out) (:router/change app.schema/Router) (:message/send String) (:message/clear)
            :states (List EdnValue) EdnValue
            :effect/connect
            :reel/reset
            :reel/merge
            :effect/persist
          :schema $ quote EnumDef
        'RouteWireVal $ %{} 'CodeEntry
          :code $ quote $ defunion RouteWireVal Tag String
          :schema $ quote UnionDef
        'Router $ %{} 'CodeEntry
          :code $ quote $ defstruct Router (:name Tag)
            :title $ Option String
            :data EdnValue
            :router $ Option app.schema/Router
          :schema $ quote StructDef
        'RouterView $ %{} 'CodeEntry
          :code $ quote $ defstruct RouterView (:name Tag) (:data app.schema/ChatroomData)
          :schema $ quote StructDef
        'Session $ %{} 'CodeEntry
          :code $ quote $ defstruct Session (:id Number)
            :user-id $ Option String
            :nickname $ Option String
            :router app.schema/Router
            :messages $ Map String app.schema/Message
          :schema $ quote StructDef
        'Site $ %{} 'CodeEntry
          :code $ quote $ defstruct Site (:storage-key String) (:storage-file String) (:port Number) (:title String) (:icon String) (:dev-ui String) (:release-ui String) (:cdn-url String) (:cdn-folder String) (:upload-folder String) (:server-folder String) (:theme String)
          :schema $ quote StructDef
        'Store $ %{} 'CodeEntry
          :code $ quote $ defstruct Store (:logged-in? Bool) (:session app.schema/Session) (:reel-length Number)
            :user $ Option app.schema/UserView
            :router $ Option app.schema/RouterView
            :count-sessions Number
          :schema $ quote StructDef
        'User $ %{} 'CodeEntry
          :code $ quote $ defstruct User (:id String) (:name String)
            :nickname $ Option String
            :avatar $ Option String
            :password String
          :schema $ quote StructDef
        'UserView $ %{} 'CodeEntry
          :code $ quote $ defstruct UserView (:id String) (:name String)
            :nickname $ Option String
            :avatar $ Option String
          :schema $ quote StructDef
        'WireOp $ %{} 'CodeEntry
          :code $ quote $ defenum WireOp (:message/send String) (:message/clear) (:session/connect) (:session/disconnect)
            :session/remove-message $ Map Tag String
            :user/log-in $ List String
            :user/sign-up $ List String
            :user/log-out
            :router/change $ Map Tag $ JsNullish app.schema/RouteWireVal
            :states (List EdnValue) EdnValue
            :effect/connect
            :reel/reset
            :reel/merge
            :effect/persist
          :schema $ quote EnumDef
        'apply-server-patch $ %{} 'CodeEntry
          :code $ quote $ defn apply-server-patch (store data)
            match data
              (:list items)
                if
                  = 2 $ .len items
                  match
                    .unwrap $ .get items 0
                    (:tag kind)
                      if (= kind |patch)
                        match
                          .unwrap $ .get items 1
                          (:list raw-ops)
                            match (edn-diff/edn->twig-changes raw-ops)
                              (:err detail)
                                Result :err $ str |Invalid-changes: detail
                              (:ok changes)
                                match
                                  edn-diff/try-patch-twig-val (encode-optional-store-twig store) changes
                                  (:err error)
                                    Result :err $ str |Invalid-patch: $ edn-diff/twig-patch-error-message error
                                  (:ok next-twig) (decode-twig-nullable-store next-twig)
                          _ $ Result :err |Invalid-changes:expected-list
                        Result :err $ str |Unknown-message-kind: kind
                    _ $ Result :err |Invalid-envelope:expected-tag
                  Result :err |Invalid-envelope:expected-2-items
              _ $ Result :err |Invalid-envelope:expected-list
          :schema $ quote $ Fn (Option Store) EdnValue
            -> $ Result (Option Store) String
        'data-map $ %{} 'CodeEntry
          :code $ quote $ defn data-map (raw)
            match (try-struct->map raw)
              (:some fields) fields
              (:none)
                decode-map-as raw $ Map Tag Dynamic
          :schema $ quote $ Fn Input
            -> $ Map Tag Dynamic
            :generics Input
            :open :decode
        'database $ %{} 'CodeEntry
          :code $ quote $ def database
            Db :sessions ({}) :users ({}) :messages $ {}
          :schema $ quote Db
        'decode-chat-messages $ %{} 'CodeEntry
          :code $ quote $ defn decode-chat-messages (raw)
            filter-map-kv
              decode-map-as raw $ Map String Dynamic
              fn (id message)
                MapEntryDecision :keep id $ normalize-message message
          :schema $ quote $ Fn Input
            -> $ Map String ChatMessage
            :generics Input
            :open :decode
        'decode-credentials $ %{} 'CodeEntry
          :code $ quote $ defn decode-credentials (raw)
            let
                credentials $ decode-map-as raw $ Tuple String String
              let[] (username password) credentials $ Credentials :username username :password password
          :schema $ quote $ Fn Input (-> Credentials) (:generics Input)
        'decode-database $ %{} 'CodeEntry
          :code $ quote $ defn decode-database (raw)
            let
                data $ merge
                  {}
                    :sessions $ {}
                    :users $ {}
                    :messages $ {}
                  data-map raw
                sessions $ decode-map-as
                  .unwrap $ get data :sessions
                  Map Number Dynamic
                users $ decode-map-as
                  .unwrap $ get data :users
                  Map String Dynamic
                normalized $ -> data
                  assoc :sessions $ filter-map-kv sessions $ fn (id value)
                    MapEntryDecision :keep id $ normalize-session value
                  assoc :users $ filter-map-kv users $ fn (id value)
                    MapEntryDecision :keep id $ decode-user value
                  assoc :messages $ decode-chat-messages $ .unwrap (get data :messages)
              decode-map-as normalized 'app.schema/Db
          :schema $ quote $ Fn Input (-> Db) (:generics Input) (:open :decode)
          :tests $ []
            %{} 'TestEntry (:name |legacy-map-with-optional-chat-author)
              :code $ quote $ let
                  db $ parse-database "|{} (:users $ {} $ |u $ {} (:id |u) (:name |Ada) (:password |hash) (:nickname nil) (:avatar nil)) (:sessions $ {}) (:messages $ {} $ |t $ {} (:id |t) (:time 1000) (:text |first) (:user-id nil))"
                  user $ .unwrap $ get (:users db) |u
                  timedrop-value $ .unwrap $ get (:messages db) |t
                assert= None $ :avatar user
                assert= None $ :nickname user
                assert= |Ada $ :name user
                assert= 1000 $ :time timedrop-value
                assert= |first $ :text timedrop-value
              :tags $ #{} :migration :unit
            %{} 'TestEntry (:name |reject-malformed-message-time)
              :code $ quote $ assert= true
                .err? $ try-parse-database $ format-cirru-edn
                  {} $ :messages $ {}
                    |t $ {} (:id |t) (:time |bad) (:text |first)
              :tags $ #{} :migration :unit
            %{} 'TestEntry (:name |nominal-archive-roundtrip-keeps-optional-author)
              :code $ quote $ let
                  original $ Db :sessions ({}) :users
                    {} $ |u $ User :id |u :name |Ada :nickname None :avatar None :password |hash
                    , :messages $ {}
                      |m $ ChatMessage :id |m :text "|hello 🌸" :time 1000 :user-id $ Some |u
                      |g $ ChatMessage :id |g :text |guest :time 1001 :user-id None
                  recovered $ parse-database $ format-cirru-edn original
                assert= original recovered
                assert= (Some |u)
                  :user-id $ .unwrap $ get (:messages recovered) |m
                assert= None $ :user-id $ .unwrap
                  get (:messages recovered) |g
                assert= true $ .err? $ try-parse-database
                  format-cirru-edn $ {} $ :unknown |must-not-silently-drop
              :tags $ #{} :migration :unit
        'decode-edn-credentials $ %{} 'CodeEntry
          :code $ quote $ defn decode-edn-credentials (v)
            match v
              (:list items)
                if
                  = 2 $ .len items
                  match
                    .unwrap $ .get items 0
                    (:string username)
                      match
                        .unwrap $ .get items 1
                        (:string password)
                          Result :ok $ Credentials :username username :password password
                        _ $ Result :err "|Expected string password"
                    _ $ Result :err "|Expected string username"
                  Result :err "|Expected 2-element credentials list"
              _ $ Result :err "|Expected credentials list"
          :schema $ quote $ Fn EdnValue
            -> $ Result Credentials String
        'decode-op $ %{} 'CodeEntry
          :code $ quote $ defn decode-op (raw)
            if (enum? raw)
              match raw
                (:message/send text)
                  Op :message/send $ decode-map-as text 'String
                (:message/clear) (Op :message/clear)
                (:session/connect) (Op :session/connect)
                (:session/disconnect) (Op :session/disconnect)
                (:session/remove-message payload)
                  Op :session/remove-message $ if (string? payload) payload $ decode-map-as
                    .unwrap $ get
                      decode-map-as payload $ Map Tag Dynamic
                      , :id
                    , 'String
                (:user/log-in credentials)
                  Op :user/log-in $ decode-credentials credentials
                (:user/sign-up credentials)
                  Op :user/sign-up $ decode-credentials credentials
                (:user/log-out) (Op :user/log-out)
                (:router/change route)
                  Op :router/change $ decode-router route
                (:states cursor state)
                  Op :states
                    decode-map-as cursor $ List EdnValue
                    decode-map-as state EdnValue
                (:effect/connect) (Op :effect/connect)
                (:reel/reset) (Op :reel/reset)
                (:reel/merge) (Op :reel/merge)
                (:effect/persist) (Op :effect/persist)
                _ $ raise "|Unsupported operation"
              raise "|Expected operation enum"
          :schema $ quote $ Fn Input (-> Op) (:generics Input) (:open :decode)
          :tests $ [] $ %{} 'TestEntry (:name |checked-chat-operation-roundtrip)
            :code $ quote $ let
                typed $ Op :message/send "|hello 🌸"
              assert= (WireOp :message/send "|hello 🌸") (encode-op typed)
              assert= typed $ parse-op $ format-cirru-edn (encode-op typed)
              assert= (Op :message/clear)
                parse-op $ format-cirru-edn $ WireOp :message/clear
              assert= true $ .err? $ try-parse-op
                format-cirru-edn $ WireOp :user/log-in $ [] |Ada
              assert=
                WireOp :user/log-in $ [] |fixture-user |fixture-pass
                encode-op $ parse-op $ format-cirru-edn
                  WireOp :user/log-in $ [] |fixture-user |fixture-pass
              assert=
                WireOp :user/sign-up $ [] |fixture-user |fixture-pass
                encode-op $ parse-op $ format-cirru-edn
                  WireOp :user/sign-up $ [] |fixture-user |fixture-pass
            :tags $ #{} :migration :unit
        'decode-optional-string $ %{} 'CodeEntry
          :code $ quote $ defn decode-optional-string (raw)
            if (nil? raw) None $ if (enum? raw)
              match raw
                (:none) None
                (:some value)
                  Some $ decode-map-as value 'String
                _ $ raise |Invalid-optional-string
              Some $ decode-map-as raw 'String
          :schema $ quote $ Fn Input
            -> $ Option String
            :generics Input
            :open :decode
        'decode-router $ %{} 'CodeEntry
          :code $ quote $ defn decode-router (raw)
            let
                data $ merge
                  {} (:name :chatroom)
                    :data $ EdnValue :nil
                    :router None
                  data-map raw
                with-data $ match (get data :data)
                  (:some value)
                    if (nil? value)
                      assoc data :data $ EdnValue :nil
                      , data
                  (:none) data
                with-router $ match (get with-data :router)
                  (:some value)
                    if (nil? value) (assoc with-data :router None) with-data
                  (:none) with-data
              decode-map-as (without-legacy-nil with-router :title) 'app.schema/Router
          :schema $ quote $ Fn Input (-> Router) (:generics Input) (:open :decode)
        'decode-store $ %{} 'CodeEntry
          :code $ quote $ defn decode-store (raw)
            let
                data $ data-map raw
                normalized $ -> data
                  assoc :session $ normalize-session $ .unwrap (get data :session)
                  assoc :user $ normalize-optional-user $ .unwrap (get data :user)
                  assoc :router $ normalize-optional-router-view $ .unwrap (get data :router)
              decode-map-as normalized 'app.schema/Store
          :schema $ quote $ Fn Input (-> Store) (:generics Input) (:open :decode)
          :tests $ [] $ %{} 'TestEntry (:name |serialized-nominal-patch-keeps-chat-store)
            :code $ quote $ let
                guest $ assoc session :id 7
                before $ Store :logged-in? false :session guest :reel-length 0 :user None :router None :count-sessions 1
                user $ UserView :id |u :name |Ada :nickname None :avatar None
                message $ ChatMessage :id |m :text "|hello 🌸" :time 1000 :user-id $ Some |u
                payload $ ChatroomData :users
                  {} $ |u user
                  , :messages $ {} (|m message)
                route $ RouterView :name :chatroom :data payload
                after $ Store :logged-in? true :session
                  assoc guest :user-id $ Some |u
                  , :reel-length 1 :user (Some user) :router (Some route) :count-sessions 1
                init-frame $ .unwrap $ edn-diff/diff-client-twig None (encode-store-twig before)
                delta-frame $ .unwrap $ edn-diff/diff-client-twig
                  Some $ encode-store-twig before
                  encode-store-twig after
                applied-before $ match (edn:parse init-frame)
                  (:ok edn-v)
                    match (apply-server-patch None edn-v)
                      (:ok maybe-store) (.unwrap maybe-store)
                      (:err detail) (raise detail)
                  (:err detail) (raise detail)
                recovered $ match (edn:parse delta-frame)
                  (:ok edn-v)
                    match
                      apply-server-patch (Some applied-before) edn-v
                      (:ok maybe-store) (.unwrap maybe-store)
                      (:err detail) (raise detail)
                  (:err detail) (raise detail)
              assert= before applied-before
              assert= after recovered
            :tags $ #{} :migration :unit
        'decode-twig-bool $ %{} 'CodeEntry
          :code $ quote $ defn decode-twig-bool (v)
            match v
              (:bool b) (Result :ok b)
              _ $ Result :err |Expected-bool
          :schema $ quote $ Fn edn-diff/TwigVal
            -> $ Result Bool String
        'decode-twig-chat-message $ %{} 'CodeEntry
          :code $ quote $ defn decode-twig-chat-message (v)
            match v
              (:map entries)
                match (twig-field entries |id decode-twig-string)
                  (:err detail) (Result :err detail)
                  (:ok id)
                    match (twig-field entries |text decode-twig-string)
                      (:err detail) (Result :err detail)
                      (:ok text)
                        match (twig-field entries |time decode-twig-number)
                          (:err detail) (Result :err detail)
                          (:ok time)
                            let
                                user-id-res $ match
                                  edn-diff/twig-map-find entries $ edn-diff/TwigKey :tag |user-id
                                  (:none) (Result :ok None)
                                  (:some val) (decode-twig-opt-string val)
                              match user-id-res
                                (:err detail) (Result :err detail)
                                (:ok user-id)
                                  Result :ok $ ChatMessage :id id :text text :time time :user-id user-id
              _ $ Result :err |Expected-chat-message-map
          :schema $ quote $ Fn edn-diff/TwigVal
            -> $ Result ChatMessage String
        'decode-twig-chatroom-data $ %{} 'CodeEntry
          :code $ quote $ defn decode-twig-chatroom-data (v)
            match v
              (:map entries)
                match
                  twig-field entries |users $ fn (item) (decode-twig-str-map item decode-twig-user-view)
                  (:err detail) (Result :err detail)
                  (:ok users)
                    match
                      twig-field entries |messages $ fn (item) (decode-twig-str-map item decode-twig-chat-message)
                      (:err detail) (Result :err detail)
                      (:ok messages)
                        Result :ok $ ChatroomData :users users :messages messages
              _ $ Result :err |Expected-chatroom-data-map
          :schema $ quote $ Fn edn-diff/TwigVal
            -> $ Result ChatroomData String
        'decode-twig-database $ %{} 'CodeEntry
          :code $ quote $ defn decode-twig-database (v)
            match v
              (:map entries)
                let
                    unknown-key $ .foldl entries
                      assert-type None $ Option String
                      fn (acc entry)
                        match acc
                          (:some found) (Some found)
                          (:none)
                            match (:key entry)
                              (:tag k)
                                if
                                  or (= k |sessions)
                                    or (= k |users) (= k |messages)
                                  , None $ Some k
                              _ $ Some |non-tag-key
                  match unknown-key
                    (:some k)
                      Result :err $ str "|Unknown database field :" k
                    (:none)
                      let
                          sessions-res $ match
                            edn-diff/twig-map-find entries $ edn-diff/TwigKey :tag |sessions
                            (:none)
                              Result :ok $ {}
                            (:some val) (decode-twig-num-map val decode-twig-session)
                          users-res $ match
                            edn-diff/twig-map-find entries $ edn-diff/TwigKey :tag |users
                            (:none)
                              Result :ok $ {}
                            (:some val) (decode-twig-str-map val decode-twig-user)
                          messages-res $ match
                            edn-diff/twig-map-find entries $ edn-diff/TwigKey :tag |messages
                            (:none)
                              Result :ok $ {}
                            (:some val) (decode-twig-str-map val decode-twig-chat-message)
                        match sessions-res
                          (:err detail) (Result :err detail)
                          (:ok sessions)
                            match users-res
                              (:err detail) (Result :err detail)
                              (:ok users)
                                match messages-res
                                  (:err detail) (Result :err detail)
                                  (:ok messages)
                                    Result :ok $ Db :sessions sessions :users users :messages messages
              _ $ Result :err |Expected-database-map
          :schema $ quote $ Fn edn-diff/TwigVal
            -> $ Result Db String
        'decode-twig-message $ %{} 'CodeEntry
          :code $ quote $ defn decode-twig-message (v)
            match v
              (:map entries)
                match (twig-field entries |id decode-twig-string)
                  (:err detail) (Result :err detail)
                  (:ok id)
                    match (twig-field entries |text decode-twig-string)
                      (:err detail) (Result :err detail)
                      (:ok text)
                        Result :ok $ Message :id id :text text
              _ $ Result :err |Expected-message-map
          :schema $ quote $ Fn edn-diff/TwigVal
            -> $ Result Message String
        'decode-twig-nullable-store $ %{} 'CodeEntry
          :code $ quote $ defn decode-twig-nullable-store (v)
            match v
              (:nil) (Result :ok None)
              _ $ match (decode-twig-store v)
                (:err detail) (Result :err detail)
                (:ok store)
                  Result :ok $ Some store
          :schema $ quote $ Fn edn-diff/TwigVal
            -> $ Result (Option Store) String
        'decode-twig-num-map $ %{} 'CodeEntry
          :code $ quote $ defn decode-twig-num-map (v value-decoder)
            match v
              (:map entries)
                .foldl entries
                  assert-type
                    Result :ok $ {}
                    Result (Map Number T) String
                  fn (acc entry)
                    match acc
                      (:err detail) (Result :err detail)
                      (:ok items)
                        match (:key entry)
                          (:number k)
                            match
                              value-decoder $ :val entry
                              (:err detail)
                                Result :err $ str "|Invalid map entry " k "| - " detail
                              (:ok decoded)
                                Result :ok $ assoc items k decoded
                          _ $ Result :err |Expected-number-map-key
              _ $ Result :err |Expected-map
          :schema $ quote $ Fn edn-diff/TwigVal
            Fn edn-diff/TwigVal $ -> $ Result T String
            -> $ Result (Map Number T) String
            :generics T
        'decode-twig-number $ %{} 'CodeEntry
          :code $ quote $ defn decode-twig-number (v)
            match v
              (:number n) (Result :ok n)
              _ $ Result :err |Expected-number
          :schema $ quote $ Fn edn-diff/TwigVal
            -> $ Result Number String
        'decode-twig-opt-string $ %{} 'CodeEntry
          :code $ quote $ defn decode-twig-opt-string (v)
            match v
              (:nil) (Result :ok None)
              (:string s)
                Result :ok $ Some s
              _ $ Result :err |Expected-optional-string
          :schema $ quote $ Fn edn-diff/TwigVal
            -> $ Result (Option String) String
        'decode-twig-router $ %{} 'CodeEntry
          :code $ quote $ defn decode-twig-router (v)
            match v
              (:map entries)
                let
                    name-res $ match
                      edn-diff/twig-map-find entries $ edn-diff/TwigKey :tag |name
                      (:none) (Result :ok :chatroom)
                      (:some val) (decode-twig-tag val)
                    title-res $ match
                      edn-diff/twig-map-find entries $ edn-diff/TwigKey :tag |title
                      (:none) (Result :ok None)
                      (:some val) (decode-twig-opt-string val)
                    data-val $ match
                      edn-diff/twig-map-find entries $ edn-diff/TwigKey :tag |data
                      (:none) (EdnValue :nil)
                      (:some val) (edn-diff/twig-val->edn val)
                    child-res $ match
                      edn-diff/twig-map-find entries $ edn-diff/TwigKey :tag |router
                      (:none) (Result :ok None)
                      (:some raw-child)
                        match raw-child
                          (:nil) (Result :ok None)
                          _ $ match (decode-twig-router raw-child)
                            (:err detail) (Result :err detail)
                            (:ok child)
                              Result :ok $ Some child
                  match name-res
                    (:err detail) (Result :err detail)
                    (:ok name)
                      match title-res
                        (:err detail) (Result :err detail)
                        (:ok title)
                          match child-res
                            (:err detail) (Result :err detail)
                            (:ok child)
                              Result :ok $ Router :name name :title title :data data-val :router child
              _ $ Result :err |Expected-router-map
          :schema $ quote $ Fn edn-diff/TwigVal
            -> $ Result Router String
        'decode-twig-router-view $ %{} 'CodeEntry
          :code $ quote $ defn decode-twig-router-view (v)
            match v
              (:map entries)
                match (twig-field entries |name decode-twig-tag)
                  (:err detail) (Result :err detail)
                  (:ok name)
                    match (twig-field entries |data decode-twig-chatroom-data)
                      (:err detail) (Result :err detail)
                      (:ok payload)
                        Result :ok $ RouterView :name name :data payload
              _ $ Result :err |Expected-router-view-map
          :schema $ quote $ Fn edn-diff/TwigVal
            -> $ Result RouterView String
        'decode-twig-session $ %{} 'CodeEntry
          :code $ quote $ defn decode-twig-session (v)
            match v
              (:map entries)
                match (twig-field entries |id decode-twig-number)
                  (:err detail) (Result :err detail)
                  (:ok id)
                    let
                        user-id-res $ match
                          edn-diff/twig-map-find entries $ edn-diff/TwigKey :tag |user-id
                          (:none) (Result :ok None)
                          (:some val) (decode-twig-opt-string val)
                        nickname-res $ match
                          edn-diff/twig-map-find entries $ edn-diff/TwigKey :tag |nickname
                          (:none) (Result :ok None)
                          (:some val) (decode-twig-opt-string val)
                        router-res $ match
                          edn-diff/twig-map-find entries $ edn-diff/TwigKey :tag |router
                          (:none) (Result :ok router)
                          (:some val) (decode-twig-router val)
                        messages-res $ match
                          edn-diff/twig-map-find entries $ edn-diff/TwigKey :tag |messages
                          (:none)
                            Result :ok $ {}
                          (:some val) (decode-twig-str-map val decode-twig-message)
                      match user-id-res
                        (:err detail) (Result :err detail)
                        (:ok user-id)
                          match nickname-res
                            (:err detail) (Result :err detail)
                            (:ok nickname)
                              match router-res
                                (:err detail) (Result :err detail)
                                (:ok route)
                                  match messages-res
                                    (:err detail) (Result :err detail)
                                    (:ok messages)
                                      Result :ok $ Session :id id :user-id user-id :nickname nickname :router route :messages messages
              _ $ Result :err |Expected-session-map
          :schema $ quote $ Fn edn-diff/TwigVal
            -> $ Result Session String
        'decode-twig-store $ %{} 'CodeEntry
          :code $ quote $ defn decode-twig-store (v)
            match v
              (:map entries)
                match (twig-field entries |logged-in? decode-twig-bool)
                  (:err detail) (Result :err detail)
                  (:ok logged-in?)
                    match (twig-field entries |session decode-twig-session)
                      (:err detail) (Result :err detail)
                      (:ok sess)
                        match (twig-field entries |reel-length decode-twig-number)
                          (:err detail) (Result :err detail)
                          (:ok reel-length)
                            match
                              twig-field entries |user $ fn (item)
                                match item
                                  (:nil) (Result :ok None)
                                  _ $ match (decode-twig-user-view item)
                                    (:err detail) (Result :err detail)
                                    (:ok u)
                                      Result :ok $ Some u
                              (:err detail) (Result :err detail)
                              (:ok user)
                                match
                                  twig-field entries |router $ fn (item)
                                    match item
                                      (:nil) (Result :ok None)
                                      _ $ match (decode-twig-router-view item)
                                        (:err detail) (Result :err detail)
                                        (:ok rv)
                                          Result :ok $ Some rv
                                  (:err detail) (Result :err detail)
                                  (:ok rv)
                                    match (twig-field entries |count-sessions decode-twig-number)
                                      (:err detail) (Result :err detail)
                                      (:ok count-sessions)
                                        Result :ok $ Store :logged-in? logged-in? :session sess :reel-length reel-length :user user :router rv :count-sessions count-sessions
              _ $ Result :err |Expected-store-map
          :schema $ quote $ Fn edn-diff/TwigVal
            -> $ Result Store String
        'decode-twig-str-map $ %{} 'CodeEntry
          :code $ quote $ defn decode-twig-str-map (v value-decoder)
            match v
              (:map entries)
                .foldl entries
                  assert-type
                    Result :ok $ {}
                    Result (Map String T) String
                  fn (acc entry)
                    match acc
                      (:err detail) (Result :err detail)
                      (:ok items)
                        match (:key entry)
                          (:string k)
                            match
                              value-decoder $ :val entry
                              (:err detail)
                                Result :err $ str "|Invalid map entry " k "| - " detail
                              (:ok decoded)
                                Result :ok $ assoc items k decoded
                          _ $ Result :err |Expected-string-map-key
              _ $ Result :err |Expected-map
          :schema $ quote $ Fn edn-diff/TwigVal
            Fn edn-diff/TwigVal $ -> $ Result T String
            -> $ Result (Map String T) String
            :generics T
        'decode-twig-string $ %{} 'CodeEntry
          :code $ quote $ defn decode-twig-string (v)
            match v
              (:string s) (Result :ok s)
              _ $ Result :err |Expected-string
          :schema $ quote $ Fn edn-diff/TwigVal
            -> $ Result String String
        'decode-twig-tag $ %{} 'CodeEntry
          :code $ quote $ defn decode-twig-tag (v)
            match v
              (:tag t)
                Result :ok $ to-tag t
              _ $ Result :err |Expected-tag
          :schema $ quote $ Fn edn-diff/TwigVal
            -> $ Result Tag String
        'decode-twig-user $ %{} 'CodeEntry
          :code $ quote $ defn decode-twig-user (v)
            match v
              (:map entries)
                match (twig-field entries |id decode-twig-string)
                  (:err detail) (Result :err detail)
                  (:ok id)
                    match (twig-field entries |name decode-twig-string)
                      (:err detail) (Result :err detail)
                      (:ok name)
                        match (twig-field entries |password decode-twig-string)
                          (:err detail) (Result :err detail)
                          (:ok password)
                            let
                                nickname-res $ match
                                  edn-diff/twig-map-find entries $ edn-diff/TwigKey :tag |nickname
                                  (:none) (Result :ok None)
                                  (:some val) (decode-twig-opt-string val)
                                avatar-res $ match
                                  edn-diff/twig-map-find entries $ edn-diff/TwigKey :tag |avatar
                                  (:none) (Result :ok None)
                                  (:some val) (decode-twig-opt-string val)
                              match nickname-res
                                (:err detail) (Result :err detail)
                                (:ok nickname)
                                  match avatar-res
                                    (:err detail) (Result :err detail)
                                    (:ok avatar)
                                      Result :ok $ User :id id :name name :nickname nickname :avatar avatar :password password
              _ $ Result :err |Expected-user-map
          :schema $ quote $ Fn edn-diff/TwigVal
            -> $ Result User String
        'decode-twig-user-view $ %{} 'CodeEntry
          :code $ quote $ defn decode-twig-user-view (v)
            match v
              (:map entries)
                match (twig-field entries |id decode-twig-string)
                  (:err detail) (Result :err detail)
                  (:ok id)
                    match (twig-field entries |name decode-twig-string)
                      (:err detail) (Result :err detail)
                      (:ok name)
                        match (twig-field entries |nickname decode-twig-opt-string)
                          (:err detail) (Result :err detail)
                          (:ok nickname)
                            match (twig-field entries |avatar decode-twig-opt-string)
                              (:err detail) (Result :err detail)
                              (:ok avatar)
                                Result :ok $ UserView :id id :name name :nickname nickname :avatar avatar
              _ $ Result :err |Expected-user-view-map
          :schema $ quote $ Fn edn-diff/TwigVal
            -> $ Result UserView String
        'decode-user $ %{} 'CodeEntry
          :code $ quote $ defn decode-user (raw)
            decode-map-as
              -> (data-map raw) (without-legacy-nil :nickname) (without-legacy-nil :avatar)
              , User
          :schema $ quote $ Fn Input (-> User) (:generics Input) (:open :decode)
        'decode-user-view $ %{} 'CodeEntry
          :code $ quote $ defn decode-user-view (raw)
            decode-map-as
              -> (data-map raw) (without-legacy-nil :nickname) (without-legacy-nil :avatar)
              , UserView
          :schema $ quote $ Fn Input (-> UserView) (:generics Input) (:open :decode)
        'encode-chat-message-twig $ %{} 'CodeEntry
          :code $ quote $ defn encode-chat-message-twig (m)
            edn-diff/TwigVal :map $ []
              edn-diff/twig-entry-tag |id $ edn-diff/TwigVal :string $ :id m
              edn-diff/twig-entry-tag |text $ edn-diff/TwigVal :string $ :text m
              edn-diff/twig-entry-tag |time $ edn-diff/TwigVal :number $ :time m
              edn-diff/twig-entry-tag |user-id $ edn-diff/twig-opt-str $ :user-id m
          :schema $ quote $ Fn ChatMessage (-> edn-diff/TwigVal)
        'encode-op $ %{} 'CodeEntry
          :doc "|Legacy WebSocket encoding intentionally produces anonymous Cirru EDN enum values."
          :code $ quote $ defn encode-op (op)
            match op
              (:message/send text) (WireOp :message/send text)
              (:message/clear) (WireOp :message/clear)
              (:session/connect) (WireOp :session/connect)
              (:session/disconnect) (WireOp :session/disconnect)
              (:session/remove-message id)
                WireOp :session/remove-message $ {} $ :id id
              (:user/log-in credentials)
                WireOp :user/log-in $ [] (:username credentials) (:password credentials)
              (:user/sign-up credentials)
                WireOp :user/sign-up $ [] (:username credentials) (:password credentials)
              (:user/log-out) (WireOp :user/log-out)
              (:router/change route)
                let
                    base $ assert-type
                      {} $ :name $ :name route
                      Map Tag $ JsNullish RouteWireVal
                  match (:title route)
                    (:none) (WireOp :router/change base)
                    (:some title)
                      WireOp :router/change $ assoc base :title title
              (:states cursor state) (WireOp :states cursor state)
              (:effect/connect) (WireOp :effect/connect)
              (:reel/reset) (WireOp :reel/reset)
              (:reel/merge) (WireOp :reel/merge)
              (:effect/persist) (WireOp :effect/persist)
          :schema $ quote $ Fn Op (-> WireOp)
        'encode-optional-store-twig $ %{} 'CodeEntry
          :code $ quote $ defn encode-optional-store-twig (maybe-store)
            match maybe-store
              (:none) (edn-diff/TwigVal :nil)
              (:some store) (encode-store-twig store)
          :schema $ quote $ Fn (Option Store) (-> edn-diff/TwigVal)
        'encode-router-twig $ %{} 'CodeEntry
          :code $ quote $ defn encode-router-twig (r)
            edn-diff/TwigVal :map $ []
              edn-diff/twig-entry-tag |name $ edn-diff/TwigVal :tag $ to-string (:name r)
              edn-diff/twig-entry-tag |title $ edn-diff/twig-opt-str $ :title r
              edn-diff/twig-entry-tag |data $ .unwrap-or
                edn-diff/edn->twig-val $ :data r
                edn-diff/TwigVal :nil
              edn-diff/twig-entry-tag |router $ match (:router r)
                (:none) (edn-diff/TwigVal :nil)
                (:some child) (encode-router-twig child)
          :schema $ quote $ Fn Router (-> edn-diff/TwigVal)
        'encode-router-view-twig $ %{} 'CodeEntry
          :code $ quote $ defn encode-router-view-twig (rv)
            let
                payload $ :data rv
              edn-diff/TwigVal :map $ []
                edn-diff/twig-entry-tag |name $ edn-diff/TwigVal :tag $ to-string (:name rv)
                edn-diff/twig-entry-tag |data $ edn-diff/TwigVal :map $ []
                  edn-diff/twig-entry-tag |users $ edn-diff/TwigVal :map $ .foldl
                    map-entries $ :users payload
                    assert-type ([]) (List edn-diff/TwigEntry)
                    fn (acc entry)
                      conj acc $ edn-diff/twig-entry-str (:key entry)
                        encode-user-view-twig $ :value entry
                  edn-diff/twig-entry-tag |messages $ edn-diff/TwigVal :map $ .foldl
                    map-entries $ :messages payload
                    assert-type ([]) (List edn-diff/TwigEntry)
                    fn (acc entry)
                      conj acc $ edn-diff/twig-entry-str (:key entry)
                        encode-chat-message-twig $ :value entry
          :schema $ quote $ Fn RouterView (-> edn-diff/TwigVal)
        'encode-session-twig $ %{} 'CodeEntry
          :code $ quote $ defn encode-session-twig (s)
            edn-diff/TwigVal :map $ []
              edn-diff/twig-entry-tag |id $ edn-diff/TwigVal :number $ :id s
              edn-diff/twig-entry-tag |user-id $ edn-diff/twig-opt-str $ :user-id s
              edn-diff/twig-entry-tag |nickname $ edn-diff/twig-opt-str $ :nickname s
              edn-diff/twig-entry-tag |router $ encode-router-twig $ :router s
              edn-diff/twig-entry-tag |messages $ edn-diff/TwigVal :map $ .foldl
                map-entries $ :messages s
                assert-type ([]) (List edn-diff/TwigEntry)
                fn (acc entry)
                  let
                      msg $ :value entry
                    conj acc $ edn-diff/twig-entry-str (:key entry)
                      edn-diff/TwigVal :map $ []
                        edn-diff/twig-entry-tag |id $ edn-diff/TwigVal :string $ :id msg
                        edn-diff/twig-entry-tag |text $ edn-diff/TwigVal :string $ :text msg
          :schema $ quote $ Fn Session (-> edn-diff/TwigVal)
        'encode-store-twig $ %{} 'CodeEntry
          :code $ quote $ defn encode-store-twig (store)
            edn-diff/TwigVal :map $ []
              edn-diff/twig-entry-tag |logged-in? $ edn-diff/TwigVal :bool $ :logged-in? store
              edn-diff/twig-entry-tag |session $ encode-session-twig $ :session store
              edn-diff/twig-entry-tag |reel-length $ edn-diff/TwigVal :number $ :reel-length store
              edn-diff/twig-entry-tag |user $ match (:user store)
                (:none) (edn-diff/TwigVal :nil)
                (:some u) (encode-user-view-twig u)
              edn-diff/twig-entry-tag |router $ match (:router store)
                (:none) (edn-diff/TwigVal :nil)
                (:some rv) (encode-router-view-twig rv)
              edn-diff/twig-entry-tag |count-sessions $ edn-diff/TwigVal :number $ :count-sessions store
          :schema $ quote $ Fn Store (-> edn-diff/TwigVal)
        'encode-user-view-twig $ %{} 'CodeEntry
          :code $ quote $ defn encode-user-view-twig (u)
            edn-diff/TwigVal :map $ []
              edn-diff/twig-entry-tag |id $ edn-diff/TwigVal :string $ :id u
              edn-diff/twig-entry-tag |name $ edn-diff/TwigVal :string $ :name u
              edn-diff/twig-entry-tag |nickname $ edn-diff/twig-opt-str $ :nickname u
              edn-diff/twig-entry-tag |avatar $ edn-diff/twig-opt-str $ :avatar u
          :schema $ quote $ Fn UserView (-> edn-diff/TwigVal)
        'normalize-message $ %{} 'CodeEntry
          :code $ quote $ defn normalize-message (raw)
            decode-map-as
              without-legacy-nil (data-map raw) :user-id
              , ChatMessage
          :schema $ quote $ Fn Input (-> ChatMessage) (:generics Input) (:open :decode)
        'normalize-optional-router-view $ %{} 'CodeEntry
          :code $ quote $ defn normalize-optional-router-view (raw)
            if (nil? raw) None $ if (enum? raw)
              match raw
                (:none) None
                (:some value)
                  Some $ normalize-router-view value
                _ $ raise |Invalid-optional-router
              Some $ normalize-router-view raw
          :schema $ quote $ Fn Input
            -> $ Option RouterView
            :generics Input
            :open :decode
        'normalize-optional-user $ %{} 'CodeEntry
          :code $ quote $ defn normalize-optional-user (raw)
            if (nil? raw) None $ if (enum? raw)
              match raw
                (:none) None
                (:some value)
                  Some $ decode-user-view value
                _ $ raise |Invalid-optional-user
              Some $ decode-user-view raw
          :schema $ quote $ Fn Input
            -> $ Option UserView
            :generics Input
            :open :decode
        'normalize-router-view $ %{} 'CodeEntry
          :code $ quote $ defn normalize-router-view (raw)
            let
                data $ data-map raw
                payload $ data-map $ .unwrap (get data :data)
                users $ decode-map-as
                  .unwrap $ get payload :users
                  Map String Dynamic
                messages $ decode-chat-messages $ .unwrap (get payload :messages)
                normalized $ -> payload
                  assoc :users $ filter-map-kv users $ fn (id user)
                    MapEntryDecision :keep id $ decode-user-view user
                  assoc :messages messages
              decode-map-as
                assoc data :data $ decode-map-as normalized ChatroomData
                , RouterView
          :schema $ quote $ Fn Input (-> RouterView) (:generics Input) (:open :decode)
        'normalize-session $ %{} 'CodeEntry
          :code $ quote $ defn normalize-session (raw)
            let
                data $ data-map raw
                route $ .unwrap-or (get data :router)
                  {} $ :name :chatroom
              decode-map-as
                -> data (without-legacy-nil :user-id) (without-legacy-nil :nickname)
                  assoc :router $ decode-router route
                  assoc :messages $ filter-map-kv
                    decode-map-as
                      .unwrap-or (get data :messages) ({})
                      Map String Dynamic
                    fn (id message)
                      MapEntryDecision :keep id $ decode-map-as (data-map message) Message
                , Session
          :schema $ quote $ Fn Input (-> Session) (:generics Input) (:open :decode)
        'parse-database $ %{} 'CodeEntry
          :code $ quote $ defn parse-database (content)
            match (try-parse-database content)
              (:ok db) db
              (:err detail) (raise detail)
          :schema $ quote $ Fn String (-> Db)
        'parse-op $ %{} 'CodeEntry
          :code $ quote $ defn parse-op (raw)
            match (try-parse-op raw)
              (:ok op) op
              (:err detail) (raise detail)
          :schema $ quote $ Fn String (-> Op)
        'router $ %{} 'CodeEntry
          :code $ quote $ def router
            Router :name :chatroom :title None :data (EdnValue :nil) :router None
          :schema $ quote Router
        'session $ %{} 'CodeEntry
          :code $ quote $ def session
            Session :id 0 :user-id None :nickname None :router router :messages $ {}
          :schema $ quote Session
        'try-parse-database $ %{} 'CodeEntry
          :code $ quote $ defn try-parse-database (content)
            match (try-parse-cirru-edn-as content Db)
              (:ok db) (Result :ok db)
              (:err nominal-err)
                match (edn:parse content)
                  (:err _) (Result :err nominal-err)
                  (:ok edn-val)
                    match (edn-diff/edn->twig-val edn-val)
                      (:err detail) (Result :err detail)
                      (:ok twig-val) (decode-twig-database twig-val)
          :schema $ quote $ Fn String
            -> $ Result Db String
        'try-parse-op $ %{} 'CodeEntry
          :code $ quote $ defn try-parse-op (raw)
            let
                trimmed $ trim raw
                normalized $ cond
                    starts-with? trimmed "|%:: 'Op "
                    str "|[] " $ .slice trimmed 8
                  (starts-with? trimmed "|%:: 'WireOp ")
                    str "|[] " $ .slice trimmed 12
                  (starts-with? trimmed "|:: ")
                    str "|[] " $ .slice trimmed 3
                  true |
              if (empty? normalized) (Result :err "|Expected operation enum")
                match (edn:parse normalized)
                  (:err detail) (Result :err detail)
                  (:ok value)
                    match value
                      (:list items)
                        if (empty? items) (Result :err "|Expected operation enum")
                          let
                              head $ .unwrap $ .get items 0
                              len $ .len items
                              op-name $ match head
                                (:symbol s) (Some s)
                                (:tag s) (Some s)
                                _ None
                            match op-name
                              (:none) (Result :err "|Expected operation enum")
                              (:some name)
                                case name
                                  |message/send $ if (= 2 len)
                                    match
                                      .unwrap $ .get items 1
                                      (:string text)
                                        Result :ok $ Op :message/send text
                                      _ $ Result :err "|Expected string message text"
                                    Result :err "|Operation payload arity mismatch"
                                  |message/clear $ if (= 1 len)
                                    Result :ok $ Op :message/clear
                                    Result :err "|Operation payload arity mismatch"
                                  |session/connect $ if (= 1 len)
                                    Result :ok $ Op :session/connect
                                    Result :err "|Operation payload arity mismatch"
                                  |session/disconnect $ if (= 1 len)
                                    Result :ok $ Op :session/disconnect
                                    Result :err "|Operation payload arity mismatch"
                                  |session/remove-message $ if (= 2 len)
                                    match
                                      .unwrap $ .get items 1
                                      (:string id)
                                        Result :ok $ Op :session/remove-message id
                                      (:map m)
                                        match
                                          get m $ EdnValue :tag |id
                                          (:some id-val)
                                            match id-val
                                              (:string id)
                                                Result :ok $ Op :session/remove-message id
                                              _ $ Result :err "|Expected string message id"
                                          (:none) (Result :err "|Missing message id")
                                      _ $ Result :err "|Expected string or map for remove-message"
                                    Result :err "|Operation payload arity mismatch"
                                  |user/log-in $ if (= 2 len)
                                    match
                                      decode-edn-credentials $ .unwrap $ .get items 1
                                      (:err detail) (Result :err detail)
                                      (:ok creds)
                                        Result :ok $ Op :user/log-in creds
                                    Result :err "|Operation payload arity mismatch"
                                  |user/sign-up $ if (= 2 len)
                                    match
                                      decode-edn-credentials $ .unwrap $ .get items 1
                                      (:err detail) (Result :err detail)
                                      (:ok creds)
                                        Result :ok $ Op :user/sign-up creds
                                    Result :err "|Operation payload arity mismatch"
                                  |user/log-out $ if (= 1 len)
                                    Result :ok $ Op :user/log-out
                                    Result :err "|Operation payload arity mismatch"
                                  |router/change $ if (= 2 len)
                                    match
                                      edn-diff/edn->twig-val $ .unwrap $ .get items 1
                                      (:err detail) (Result :err detail)
                                      (:ok twig-val)
                                        match (decode-twig-router twig-val)
                                          (:err detail) (Result :err detail)
                                          (:ok route)
                                            Result :ok $ Op :router/change route
                                    Result :err "|Operation payload arity mismatch"
                                  |effect/connect $ if (= 1 len)
                                    Result :ok $ Op :effect/connect
                                    Result :err "|Operation payload arity mismatch"
                                  |reel/reset $ if (= 1 len)
                                    Result :ok $ Op :reel/reset
                                    Result :err "|Operation payload arity mismatch"
                                  |reel/merge $ if (= 1 len)
                                    Result :ok $ Op :reel/merge
                                    Result :err "|Operation payload arity mismatch"
                                  |effect/persist $ if (= 1 len)
                                    Result :ok $ Op :effect/persist
                                    Result :err "|Operation payload arity mismatch"
                                  name $ Result :err "|Unsupported operation"
                      _ $ Result :err "|Expected operation enum"
          :schema $ quote $ Fn String
            -> $ Result Op String
        'twig-field $ %{} 'CodeEntry
          :code $ quote $ defn twig-field (entries key-name decoder)
            match
              edn-diff/twig-map-find entries $ edn-diff/TwigKey :tag key-name
              (:none)
                Result :err $ str "|Missing field :" key-name
              (:some val)
                match (decoder val)
                  (:ok decoded) (Result :ok decoded)
                  (:err detail)
                    Result :err $ str "|Invalid field :" key-name "| - " detail
          :schema $ quote $ Fn (List edn-diff/TwigEntry) String
            Fn edn-diff/TwigVal $ -> $ Result T String
            -> $ Result T String
            :generics T
        'without-legacy-nil $ %{} 'CodeEntry
          :code $ quote $ defn without-legacy-nil (data key)
            match
              .and-then (get data key) decode-optional-string
              (:none) (dissoc data key)
              (:some value) (assoc data key value)
          :schema $ quote $ Fn (Map Tag Dynamic) Tag
            -> $ Map Tag Dynamic
            :open :decode
      :ns $ %{} 'NsEntry $ :code
        quote $ ns app.schema $ :require (recollect.edn-diff :as edn-diff)
    'app.server $ %{} 'FileEntry
      :defs $ {}
        '*client-caches $ %{} 'CodeEntry
          :code $ quote $ defref *client-caches ({})
          :schema $ quote $ Ref (Map Number edn-diff/TwigVal)
        '*initial-db $ %{} 'CodeEntry
          :code $ quote $ defref *initial-db
            if (path-exists? storage-file)
              match
                .read-text $ FsPath :value storage-file
                (:ok content) (parse-database content)
                (:err message) (raise message)
              , schema/database
          :schema $ quote $ Ref schema/Db
        '*reader-reel $ %{} 'CodeEntry
          :code $ quote $ defref *reader-reel @*reel
          :schema $ quote $ Ref (ReelState schema/Db)
        '*reel $ %{} 'CodeEntry
          :code $ quote $ defref *reel
            ReelState :base @*initial-db :db @*initial-db :records ([]) :merged? false
          :schema $ quote $ Ref (ReelState schema/Db)
        '*sync-pending? $ %{} 'CodeEntry
          :code $ quote $ defref *sync-pending? false
          :schema $ quote $ Ref Bool
        '*tasks $ %{} 'CodeEntry
          :code $ quote $ defref *tasks ([])
          :schema $ quote $ Ref (List FfiTask)
        'changes-for $ %{} 'CodeEntry
          :code $ quote $ defn changes-for (old next) (edn-diff/diff-client-twig old next)
          :schema $ quote $ Fn (Option edn-diff/TwigVal) edn-diff/TwigVal
            -> $ Option String
        'dispatch! $ %{} 'CodeEntry
          :code $ quote $ defn dispatch! (op sid)
            match op
              (:effect/persist)
                when config/dev? $ persist-db!
              _ $ when
                or config/dev? $ match op
                  (:reel/reset) false
                  (:reel/merge) false
                  _ true
                let
                    previous @*reel
                    op-id $ generate-id!
                    op-time $ get-timestamp $ get-time!
                    next $ reel-reducer previous updater op sid op-id op-time config/dev?
                  when config/dev? $ println |Dispatch! sid
                  reset! *reel $ match op
                    (:reel/reset)
                      assoc next :db $ assoc (:db next) :sessions $ :sessions (:db previous)
                    _ next
            , &unit
          :schema $ quote $ Fn schema/Op Number (-> Unit) (:features :io :state)
        'get-backup-path! $ %{} 'CodeEntry
          :code $ quote $ defn get-backup-path! ()
            let
                now $ calcit.std.date/extract-time $ get-time!
              join-path $ [] calcit-dirname |backups
                str $ .unwrap $ get now :month
                str
                  .unwrap $ get now :day
                  , |-snapshot.cirru
          :schema $ quote $ Fn (-> String)
        'main! $ %{} 'CodeEntry
          :code $ quote $ defn main! ()
            println "|Running mode:" $ if config/dev? |dev |release
            identity @*reader-reel
            let
                port $ .fold (get-env |port)
                  fn () $ :port config/site
                  fn (raw)
                    .unwrap-or (parse-float raw) (:port config/site)
                server $ run-server! port
                render-timer $ set-interval! 200 $ fn () (render-loop!)
                persist-timer $ set-interval! 600000 $ fn () (persist-db!)
              reset! *tasks $ [] server render-timer persist-timer
              println "|Server started on port:" port
            on-control-c on-exit!
            , &unit
          :schema $ quote $ Fn (-> Unit) (:features :io :state)
        'on-exit! $ %{} 'CodeEntry
          :code $ quote $ defn on-exit! ()
            .foldl @*tasks &unit $ fn (acc task) (.cancel! task)
            reset! *tasks $ []
            persist-db!
            quit! 0
            , &unit
          :schema $ quote $ Fn (-> Unit) (:features :io :state)
        'parse-database $ %{} 'CodeEntry
          :code $ quote $ defn parse-database (content) (schema/parse-database content)
          :schema $ quote $ Fn String (-> schema/Db)
        'parse-op $ %{} 'CodeEntry
          :code $ quote $ defn parse-op (content) (schema/parse-op content)
          :schema $ quote $ Fn String (-> schema/Op)
        'persist-db! $ %{} 'CodeEntry
          :code $ quote $ defn persist-db! ()
            let
                content $ format-cirru-edn $ assoc (:db @*reel) :sessions ({})
              check-write-file! storage-file content
              check-write-file! (get-backup-path!) content
            , &unit
          :schema $ quote $ Fn (-> Unit) (:features :state)
        'reload! $ %{} 'CodeEntry
          :code $ quote $ defn reload! ()
            when (not config/dev?) (raise |Reloading-only-happens-in-dev-mode)
            reset! *reader-reel @*reel
            sync-clients! @*reader-reel
            , &unit
          :schema $ quote $ Fn (-> Unit) (:features :io :state)
        'render-loop! $ %{} 'CodeEntry
          :code $ quote $ defn render-loop! ()
            when
              or @*sync-pending? $ not $ identical? @*reader-reel @*reel
              reset! *sync-pending? false
              reset! *reader-reel @*reel
              sync-clients! @*reader-reel
            , &unit
          :schema $ quote $ Fn (-> Unit) (:features :io :state)
        'run-server! $ %{} 'CodeEntry
          :code $ quote $ defn run-server! (port)
            wss-serve!
              {} $ :port port
              fn (data)
                match data
                  (:connect sid)
                    dispatch! (schema/Op :session/connect) sid
                  (:message sid content)
                    match (schema/try-parse-op content)
                      (:ok op) (dispatch! op sid)
                      (:err error) (eprintln |Rejected-client-operation sid error)
                  (:disconnect sid)
                    do (swap! *client-caches dissoc sid)
                      dispatch! (schema/Op :session/disconnect) sid
                  (:blob sid payload) (eprintln |Unsupported-binary-message sid)
                , &unit
              Some $ .unwrap-or (get-env |IMPATIENS_BIND_ADDRESS) |0.0.0.0
          :schema $ quote $ Fn Number (-> FfiTask) (:features :io :state)
        'storage-file $ %{} 'CodeEntry
          :code $ quote $ def storage-file
            if (empty? calcit-dirname) (:storage-file config/site)
              str calcit-dirname |/ $ :storage-file config/site
          :schema $ quote String
        'sync-client! $ %{} 'CodeEntry
          :code $ quote $ defn sync-client! (sid reel)
            when (identical? reel @*reader-reel)
              match
                get
                  :sessions $ :db reel
                  , sid
                (:none) (swap! *client-caches dissoc sid)
                (:some session)
                  let
                      next-twig $ schema/encode-store-twig $ twig-container (:db reel) session (:records reel)
                    match
                      changes-for (get @*client-caches sid) next-twig
                      (:none) &unit
                      (:some frame)
                        match (wss-send! sid frame)
                          (:accepted) (swap! *client-caches assoc sid next-twig)
                          (:backpressured) (reset! *sync-pending? true)
                          (:closed) (swap! *client-caches dissoc sid)
                          (:too-large) (eprintln |Patch-exceeds-WebSocket-message-limit sid)
            , &unit
          :schema $ quote $ Fn Number (ReelState schema/Db) (-> Unit) (:features :io :state)
        'sync-clients! $ %{} 'CodeEntry
          :code $ quote $ defn sync-clients! (reel)
            wss-each! $ fn (sid) (sync-client! sid reel)
            , &unit
          :schema $ quote $ Fn (ReelState schema/Db) (-> Unit) (:features :io :state)
      :ns $ %{} 'NsEntry $ :code
        quote $ ns app.server $ :require (app.schema :as schema)
          app.updater :refer $ updater
          cumulo-reel.core :refer $ ReelState reel-reducer
          app.config :as config
          app.twig.container :refer $ twig-container
          recollect.edn-diff :as edn-diff
          wss.core :refer $ wss-serve! wss-send! wss-each!
          app.$meta :refer $ calcit-dirname
          calcit.std.fs :refer $ path-exists? check-write-file!
          calcit.std.time :refer $ set-interval!
          calcit.std.date :refer $ get-time! get-timestamp extract-time
          calcit.std.path :refer $ join-path
    'app.style $ %{} 'FileEntry
      :defs $ {} $ 'button
        %{} 'CodeEntry
          :code $ quote $ def button
            merge ui/button $ {} (:font-family ui/font-fancy)
              :background-color $ hsl 2 20 80
              :outline :none
              :width :auto
              :min-width 40
          :schema $ quote $ Map Tag respo-ui.schema/StyleValue
      :ns $ %{} 'NsEntry $ :code
        quote $ ns app.style $ :require (respo-ui.core :as ui)
          respo-ui.core :refer $ hsl
    'app.twig.container $ %{} 'FileEntry
      :defs $ {} $ 'twig-container
        %{} 'CodeEntry
          :code $ quote $ defn twig-container (db session records)
            let
                maybe-user $ match (:user-id session)
                  (:none) None
                  (:some id)
                    get (:users db) id
                user-view $ .map maybe-user $ fn (user) (twig-user user)
                route $ :router session
                route-view $ .map maybe-user $ fn (user)
                  schema/RouterView :name (:name route) :data $ schema/ChatroomData :users
                    if
                      = :chatroom $ :name route
                      filter-map-kv (:users db)
                        fn (id member)
                          MapEntryDecision :keep id $ twig-user member
                      {}
                    , :messages $ if
                      = :chatroom $ :name route
                      :messages db
                      {}
              schema/Store :logged-in? (.some? maybe-user) :session session :reel-length (.len records) :user user-view :router route-view :count-sessions $ .len $ :sessions db
          :schema $ quote $ Fn schema/Db schema/Session (List HistoryEntry) (-> schema/Store) (:generics HistoryEntry)
          :tests $ [] $ %{} 'TestEntry (:name |projection-never-exposes-account-passwords)
            :code $ quote $ let
                user $ schema/User :id |u :name |Ada :nickname (Some |Ada) :avatar None :password |hash
                session $ assoc (assoc schema/session :id 7) :user-id $ Some |u
                db $ assoc
                  assoc schema/database :users $ {} $ |u user
                  , :sessions $ {} (7 session)
                store $ twig-container db session $ []
                expected $ schema/UserView :id |u :name |Ada :nickname (Some |Ada) :avatar None
                route $ .unwrap $ :router store
              assert= true $ :logged-in? store
              assert= 1 $ :count-sessions store
              assert= expected $ .unwrap $ :user store
              assert= expected $ .unwrap $ get
                :users $ :data route
                , |u
            :tags $ #{} :migration :unit
      :ns $ %{} 'NsEntry $ :code
        quote $ ns app.twig.container $ :require (app.schema :as schema)
          app.twig.user :refer $ twig-user
    'app.twig.user $ %{} 'FileEntry
      :defs $ {} $ 'twig-user
        %{} 'CodeEntry
          :code $ quote $ defn twig-user (user)
            schema/UserView :id (:id user) :name (:name user) :nickname (:nickname user) :avatar $ :avatar user
          :schema $ quote $ Fn schema/User (-> schema/UserView)
      :ns $ %{} 'NsEntry $ :code
        quote $ ns app.twig.user $ :require (app.schema :as schema)
    'app.updater $ %{} 'FileEntry
      :defs $ {} $ 'updater
        %{} 'CodeEntry
          :code $ quote $ defn updater (db op sid op-id op-time)
            match op
              (:session/connect) (session/connect db sid op-id op-time)
              (:session/disconnect) (session/disconnect db sid op-id op-time)
              (:session/remove-message id) (session/remove-message db id sid op-id op-time)
              (:user/log-in credentials) (user/log-in db credentials sid op-id op-time)
              (:user/sign-up credentials) (user/sign-up db credentials sid op-id op-time)
              (:user/log-out) (user/log-out db sid op-id op-time)
              (:router/change route) (router/change db route sid op-id op-time)
              (:states cursor state) db
              (:effect/connect) db
              (:reel/reset) db
              (:reel/merge) db
              (:effect/persist) db
              (:message/send text) (message/send db text sid op-id op-time)
              (:message/clear) (message/clear db sid op-id op-time)
          :schema $ quote $ Fn schema/Db schema/Op Number String Number (-> schema/Db)
          :tests $ []
            %{} 'TestEntry (:name |signup-login-logout-and-private-password)
              :code $ quote $ let
                  connected $ updater schema/database (schema/Op :session/connect) 7 |connect 1
                  registered $ updater connected
                    schema/decode-op $ :: :user/sign-up $ [] |Ada |secret
                    , 7 |u 2
                  logged-out $ updater registered (schema/Op :user/log-out) 7 |logout 3
                  wrong $ updater logged-out
                    schema/decode-op $ :: :user/log-in $ [] |Ada |wrong
                    , 7 |wrong 4
                  logged-in $ updater wrong
                    schema/decode-op $ :: :user/log-in $ [] |Ada |secret
                    , 7 |login 5
                assert= (Some |u)
                  :user-id $ .unwrap $ get (:sessions registered) 7
                assert= None $ :user-id $ .unwrap
                  get (:sessions logged-out) 7
                assert= None $ :user-id $ .unwrap
                  get (:sessions wrong) 7
                assert= 1 $ .len $ :messages
                  .unwrap $ get (:sessions wrong) 7
                assert= (Some |u)
                  :user-id $ .unwrap $ get (:sessions logged-in) 7
              :tags $ #{} :migration :unit
            %{} 'TestEntry (:name |chat-message-clear-and-session-lifecycle)
              :code $ quote $ let
                  connected $ updater schema/database (schema/Op :session/connect) 7 |connect 1
                  registered $ updater connected
                    schema/decode-op $ :: :user/sign-up $ [] |Ada |secret
                    , 7 |u 2
                  sent $ updater registered (schema/Op :message/send "|hello 🌸") 7 |m 1000
                  message $ .unwrap $ get (:messages sent) |m
                  cleared $ updater sent (schema/Op :message/clear) 7 |clear 1001
                  disconnected $ updater cleared (schema/Op :session/disconnect) 7 |disconnect 1002
                assert= "|hello 🌸" $ :text message
                assert= 1000 $ :time message
                assert= (Some |u) (:user-id message)
                assert= ({}) (:messages cleared)
                assert= ({}) (:sessions disconnected)
              :tags $ #{} :migration :unit
      :ns $ %{} 'NsEntry $ :code
        quote $ ns app.updater $ :require (app.updater.session :as session) (app.updater.user :as user) (app.updater.router :as router) (app.updater.message :as message) (app.schema :as schema)
    'app.updater.message $ %{} 'FileEntry
      :defs $ {}
        'clear $ %{} 'CodeEntry
          :code $ quote $ defn clear (db sid op-id op-time)
            assoc db :messages $ {}
          :schema $ quote $ Fn schema/Db Number String Number (-> schema/Db)
        'send $ %{} 'CodeEntry
          :code $ quote $ defn send (db text sid op-id op-time)
            match
              get (:sessions db) sid
              (:some session)
                assoc db :messages $ assoc (:messages db) op-id $ schema/ChatMessage :id op-id :text text :time op-time :user-id (:user-id session)
              (:none) db
          :schema $ quote $ Fn schema/Db String Number String Number (-> schema/Db)
      :ns $ %{} 'NsEntry $ :code
        quote $ ns app.updater.message $ :require (app.schema :as schema)
    'app.updater.router $ %{} 'FileEntry
      :defs $ {} $ 'change
        %{} 'CodeEntry
          :code $ quote $ defn change (db route sid op-id op-time)
            session/update-session db sid $ fn (current) (assoc current :router route)
          :schema $ quote $ Fn app.schema/Db app.schema/Router Number String Number (-> app.schema/Db)
      :ns $ %{} 'NsEntry $ :code
        quote $ ns app.updater.router $ :require (app.updater.session :as session)
    'app.updater.session $ %{} 'FileEntry
      :defs $ {}
        'add-message $ %{} 'CodeEntry
          :code $ quote $ defn add-message (db sid id text)
            update-session db sid $ fn (session)
              assoc session :messages $ assoc (:messages session) id $ schema/Message :id id :text text
          :schema $ quote $ Fn schema/Db Number String String (-> schema/Db)
        'connect $ %{} 'CodeEntry
          :code $ quote $ defn connect (db sid op-id op-time)
            assoc db :sessions $ assoc (:sessions db) sid $ assoc schema/session :id sid
          :schema $ quote $ Fn schema/Db Number String Number (-> schema/Db)
        'disconnect $ %{} 'CodeEntry
          :code $ quote $ defn disconnect (db sid op-id op-time)
            assoc db :sessions $ dissoc (:sessions db) sid
          :schema $ quote $ Fn schema/Db Number String Number (-> schema/Db)
        'remove-message $ %{} 'CodeEntry
          :code $ quote $ defn remove-message (db message-id sid op-id op-time)
            update-session db sid $ fn (session)
              assoc session :messages $ dissoc (:messages session) message-id
          :schema $ quote $ Fn schema/Db String Number String Number (-> schema/Db)
        'update-session $ %{} 'CodeEntry
          :code $ quote $ defn update-session (db sid f)
            match
              get (:sessions db) sid
              (:some session)
                assoc db :sessions $ assoc (:sessions db) sid $ f session
              (:none) db
          :schema $ quote $ Fn schema/Db Number
            Fn schema/Session $ -> schema/Session
            -> schema/Db
      :ns $ %{} 'NsEntry $ :code
        quote $ ns app.updater.session $ :require (app.schema :as schema)
    'app.updater.user $ %{} 'FileEntry
      :defs $ {}
        'find-user $ %{} 'CodeEntry
          :code $ quote $ defn find-user (db username)
            find
              map-list-kv (:users db)
                fn (id user) user
              fn (user)
                = username $ :name user
          :schema $ quote $ Fn schema/Db String
            -> $ Option schema/User
        'log-in $ %{} 'CodeEntry
          :code $ quote $ defn log-in (db credentials sid op-id op-time)
            let
                username $ :username credentials
                password $ :password credentials
              match (find-user db username)
                (:some user)
                  if
                    = (md5 password) (:password user)
                    session/update-session db sid $ fn (current)
                      assoc current :user-id $ Some $ :id user
                    session/add-message db sid op-id $ str "|Wrong password for " username
                (:none)
                  session/add-message db sid op-id $ str "|No user named: " username
          :schema $ quote $ Fn schema/Db schema/Credentials Number String Number (-> schema/Db)
        'log-out $ %{} 'CodeEntry
          :code $ quote $ defn log-out (db sid op-id op-time)
            session/update-session db sid $ fn (current) (assoc current :user-id None)
          :schema $ quote $ Fn schema/Db Number String Number (-> schema/Db)
        'sign-up $ %{} 'CodeEntry
          :code $ quote $ defn sign-up (db credentials sid op-id op-time)
            let
                username $ :username credentials
                password $ :password credentials
              match (find-user db username)
                (:some user)
                  session/add-message db sid op-id $ str "|Name is taken: " username
                (:none)
                  let
                      new-user $ schema/User :id op-id :name username :nickname (Some username) :avatar None :password $ md5 password
                      next-db $ assoc db :users $ assoc (:users db) op-id new-user
                    session/update-session next-db sid $ fn (current)
                      assoc current :user-id $ Some op-id
          :schema $ quote $ Fn schema/Db schema/Credentials Number String Number (-> schema/Db)
      :ns $ %{} 'NsEntry $ :code
        quote $ ns app.updater.user $ :require (app.schema :as schema) (app.updater.session :as session)
          calcit.std.hash :refer $ md5
