/*
 * Figure Atlas — independent adaptation of Top-Conf Figure Gallery.
 * Filtering, masonry pagination, lazy-image loading, URL state and focus handling
 * adapted from https://github.com/qwdwqfwq/topconf-paper-figure-gallery (MIT).
 * Copyright (c) 2026 Top-Conf Figure Gallery contributors. See /LICENSE.
 */
(function () {
  "use strict";
  const $ = (s) => document.querySelector(s);
  if (!Array.isArray(window.FIGURES) || !window.FIGURE_LABELS) return;
  const figures = window.FIGURES.slice();
  const WEB_COLLECTION = "web-frameworks";
  const AUTHOR_COLLECTION = "author-figures";
  const ACADEMIC_VIEW = "academic";
  const PRIMARY_LEAD = "fig-102";
  const COLLECTION_LABELS = {
    [WEB_COLLECTION]:"gallery.web",
    [AUTHOR_COLLECTION]:"gallery.author"
  };
  const { domains: DOMAINS, kinds: KINDS, tags: TAGS } = window.FIGURE_LABELS;
  const VECTOR_EMAIL = "lycgosh@stu.xmu.edu.cn";
  const isCollection = key => Object.hasOwn(COLLECTION_LABELS,key);
  const academicFigures = figures.filter(f=>!isCollection(f.collection));
  const primaryFigures = figures.filter(f=>!isCollection(f.collection)||f.id===PRIMARY_LEAD);
  const collections = Object.fromEntries(Object.keys(COLLECTION_LABELS).map(key=>[key,figures.filter(f=>f.collection===key)]));
  const collectionStats = { figures:figures.length, papers:new Set(figures.map(f=>f.doi||f.paperTitle).filter(Boolean)).size };
  const TAG_ALIASES = {layout:"layout arrangement 排版",palette:"palette colour 色彩",gradient:"gradient 渐变色",typography:"font text 文字 字体",illustration:"illustration drawing icon 图标",geometry:"geometric cube circle 立方体 圆形",hierarchy:"hierarchy levels 层次"};
  const I18N = {
    zh:{"skip":"跳到图库","nav.explore":"浏览灵感","nav.saved":"我的收藏","nav.about":"关于图库","eyebrow":"A FIELD GUIDE TO SCIENTIFIC FIGURES","hero.title":"看一张好图，","hero.accent":"找到自己那张的灵感","hero.desc":"从论文真实插图中探索布局，配色与视觉叙事，把研究表达的更清楚","stat.figures":"张图例","stat.papers":"篇论文","stat.types":"类图形","stat.curated":"带着理由，看懂好图","hero.preview":"从细节中发现灵感","search.ph":"搜索图例或关键词…","random":"随机发现","filter.domain":"学科领域","filter.kind":"图形类型","filter.tag":"设计亮点","all":"全部","gallery.all":"全部灵感","gallery.academic":"论文图例","gallery.primary":"常规图例","gallery.web":"来源于网络的流程与框架图","gallery.author":"网站作者孩童时期画的图","gallery.saved":"我的收藏","reset":"清除筛选","sort.label":"排序","sort.curated":"精选顺序","sort.document":"文档顺序","sort.title":"标题 A–Z","loading":"加载更多…","empty.title":"还没有找到匹配的图例","empty.text":"试试减少筛选条件，或换一个关键词。","empty.reset":"查看全部灵感","empty.savedTitle":"从一张好图，开始你的收藏","empty.savedText":"点击图例下方的收藏按钮，积累属于自己的绘图参考。","footer.line":"看懂图的表达，找到自己的画法。","footer.source":"图例来自《图片审美积累》系列文档","footer.about":"收录说明与来源","lb.original":"查看原尺寸图片","lb.reason":"为什么收藏这张图","lb.observe":"绘图观察","lb.design":"设计亮点","lb.source":"来源论文","lb.webSource":"图片来源","lb.resources":"数据与 R 代码","lb.resourcesWithPython":"数据与代码","lb.resourceIssue":"R 语言绘图模板 · {issue}","lb.dataDownload":"下载数据（Excel）","lb.codeDownload":"下载 R 代码","lb.pythonDownload":"下载 Python 代码","lb.webCredit":"来源于小红书博主：{author}（id：{id}）","lb.webUnknown":"图片素材来源于小红书，侵权联系删除","lb.webUnspecified":"网络参考图，出处待确认，侵权联系删除","lb.takedownContact":"联系本站（GitHub）","lb.vectorTitle":"矢量 PPT 素材","lb.vectorNumber":"电脑文件编号：{code}","lb.vectorHint":"发邮件时请注明此编号，以便获取矢量 PPT 素材。","lb.vectorIssue":"申请矢量 PPT 素材：{code}","lb.takedownIssue":"图片来源或移除请求：{id}","lb.vectorIssueBody":"图例：{figure}\n电脑文件编号：{code}\n\n我想获取这张图的矢量 PPT 素材。","lb.takedownIssueBody":"图例：{figure}\n\n请说明需要更正或移除的内容：","lb.paper":"查看论文","lb.licenseLabel":"许可信息 · 文档记录","lb.save":"收藏灵感","lb.saved":"已收藏","lb.share":"复制链接","download":"下载原图","saved.local":"收藏保存在当前浏览器中。","saved.unavailable":"当前浏览器无法持久保存收藏，刷新后可能丢失。","about.title":"科研绘图灵感，来自真实图例。","about.intro":"这里关注科研图如何组织信息、呈现关系与讲述研究。概念示意、机制图、系统发育树、多面板结果和环形综述，都可以成为下一张图的起点。","about.collectionTitle":"这一版收录了什么","about.collection":"图库共 {figures} 张图例，收录 {papers} 篇论文的图例、网络参考图和网站作者早期的绘图。打开详情可查看出处、素材联系方式或下载作者绘图的数据与 R 代码。","about.useTitle":"怎么找到灵感","about.use":"按学科找到相近语境，按图形类型找到表达结构，按设计亮点观察细节。点击图片查看完整图例与来源；用收藏积累自己的参考。筛选状态与单张图例都可通过链接分享。","about.creditTitle":"代码与图片来源","about.credit":"本站基于 Top-Conf Figure Gallery 的 MIT 开源代码独立改编，调整了品牌、界面、分类和图片数据。图片的权利归原作者或出版方；许可的原始记录与已核对结果在详情中区分标注。","count":"{n} / {total} 张图例","end":"已展示 {n} 张灵感 · 看细节，也看整体","noResults":"当前筛选下没有图例","saved.added":"已加入收藏","saved.removed":"已取消收藏","copied":"链接已复制","copyFailed":"复制未完成，请复制地址栏链接。","save":"收藏这张图","unsave":"取消收藏","view":"查看 {title}","prev":"上一张","next":"下一张","close":"关闭","shareFallback":"复制图例链接","reasonLabel":"入选理由","paperCode":"文章编码","lb.licenseVerified":"许可信息 · 已核对出版社","lb.licenseSource":"出版社许可声明","lb.licenseUrl":"许可原文","lb.verifiedAt":"DOI、题目与许可已核对 · {date}"},
    en:{"skip":"Skip to gallery","nav.explore":"Explore","nav.saved":"Saved","nav.about":"About","eyebrow":"A FIELD GUIDE TO SCIENTIFIC FIGURES","hero.title":"See a good figure.","hero.accent":"Find inspiration for your own.","hero.desc":"Explore layout, color, and visual storytelling in published figures to communicate your research more clearly.","stat.figures":"figures","stat.papers":"papers","stat.types":"figure types","stat.curated":"Every figure, a reason to look closer","hero.preview":"Find inspiration in the details","search.ph":"Search figures or keywords…","random":"Surprise me","filter.domain":"Discipline","filter.kind":"Figure type","filter.tag":"Design focus","all":"All","gallery.all":"All inspiration","gallery.academic":"Paper figures","gallery.primary":"Main gallery","gallery.web":"Web flowcharts and frameworks","gallery.author":"Figures the site author made as a child","gallery.saved":"Saved figures","reset":"Clear filters","sort.label":"Sort","sort.curated":"Curated order","sort.document":"Document order","sort.title":"Title A–Z","loading":"Loading more…","empty.title":"No matching figures yet","empty.text":"Try fewer filters or a different keyword.","empty.reset":"Explore all figures","empty.savedTitle":"Start with one good figure","empty.savedText":"Use the bookmark button on a figure to build your own collection of references.","footer.line":"Understand the visual. Find your own approach.","footer.source":"Figures from the 图片审美积累 collection","footer.about":"Collection notes & sources","lb.original":"View original-size image","lb.reason":"Original selection note","lb.observe":"Design observation","lb.design":"Design focus","lb.source":"Source paper","lb.webSource":"Image source","lb.resources":"Data and R code","lb.resourcesWithPython":"Data and code","lb.resourceIssue":"R plotting template · {issue}","lb.dataDownload":"Download data (Excel)","lb.codeDownload":"Download R code","lb.pythonDownload":"Download Python code","lb.webCredit":"From Xiaohongshu creator {author} (ID: {id})","lb.webUnknown":"Image sourced from Xiaohongshu. Contact us for rights or removal requests.","lb.webUnspecified":"Web reference image; original source unconfirmed. Contact us for rights or removal requests.","lb.takedownContact":"Contact us (GitHub)","lb.vectorTitle":"Vector PowerPoint material","lb.vectorNumber":"File number: {code}","lb.vectorHint":"Include this file number in your email to request the vector PowerPoint material.","lb.vectorIssue":"Vector PowerPoint request: {code}","lb.takedownIssue":"Attribution or removal request: {id}","lb.vectorIssueBody":"Figure: {figure}\nFile number: {code}\n\nI would like to request this figure’s vector PowerPoint material.","lb.takedownIssueBody":"Figure: {figure}\n\nPlease describe the attribution correction or removal request:","lb.paper":"Open paper","lb.licenseLabel":"License · as recorded in the document","lb.save":"Save figure","lb.saved":"Saved","lb.share":"Copy link","download":"Download original image","saved.local":"Saved figures stay in this browser.","saved.unavailable":"This browser cannot persist saved figures. They may be lost on refresh.","about.title":"Scientific inspiration, from real figures.","about.intro":"A collection about how research figures organize information, show relationships and tell a story. Mechanisms, phylogenies, results and radial reviews can all be starting points for your next figure.","about.collectionTitle":"What is in this edition","about.collection":"Explore {figures} figures from {papers} papers, web references, and the site author's early work. Figure details show sources, material contacts, or the author's data and R code downloads.","about.useTitle":"How to find inspiration","about.use":"Find a context by discipline, a structure by figure type and a detail by design focus. Open a figure to see the full image and its source. Bookmark useful references. Filters and individual figures can be shared through their URLs.","about.creditTitle":"Code and image sources","about.credit":"An independent adaptation of the MIT-licensed Top-Conf Figure Gallery with new branding, interface, categories and image data. Image rights remain with the original authors or publishers. Original licence records and verified publisher information are distinguished in the details.","count":"{n} / {total} figures","end":"{n} ideas on display · Look at the details and the whole","noResults":"No figures in the current selection","saved.added":"Figure saved","saved.removed":"Figure removed","copied":"Link copied","copyFailed":"Copy did not complete. Please copy the address-bar link.","save":"Save this figure","unsave":"Unsave this figure","view":"View {title}","prev":"Previous figure","next":"Next figure","close":"Close","shareFallback":"Copy figure link","reasonLabel":"Selection note","paperCode":"Paper code","lb.licenseVerified":"Licence · publisher verified","lb.licenseSource":"Publisher rights statement","lb.licenseUrl":"Read the licence","lb.verifiedAt":"DOI, title and licence verified · {date}"}
  };
  let storageAvailable = true;
  function stored(key, fallback) { try { return localStorage.getItem(key) || fallback; } catch (_) { storageAvailable=false; return fallback; } }
  let lang = stored("figure-atlas-language","zh") === "en" ? "en" : "zh";
  let saved;
  try { const raw=JSON.parse(stored("figure-atlas-saved","[]")); saved=new Set(Array.isArray(raw) ? raw.filter(id=>figures.some(f=>f.id===id)) : []); } catch (_) { saved=new Set(); }
  function persist(key,value) { try { localStorage.setItem(key,value); } catch (_) { storageAvailable=false; } }
  const t = (key, vars={}) => (I18N[lang][key] || I18N.zh[key] || key).replace(/\{(\w+)\}/g,(_,k)=>vars[k]??collectionStats[k]??"");
  const label = (catalog,key) => catalog[key]?.[lang === "zh" ? 0 : 1] || key;
  const title = f => lang === "en" ? f.titleEn : f.title;
  const downloadName = f => f.downloadName || "FigureAtlas_"+f.id+"."+f.image.split(".").pop();
  function escapeHtml(s) { return String(s == null ? "" : s).replace(/[&<>"']/g, c=>({"&":"&amp;","<":"&lt;",">":"&gt;",'"':"&quot;","'":"&#39;"}[c])); }
  const icon = name => `<svg class="icon" aria-hidden="true"><use href="#i-${name}"/></svg>`;
  const state = {domain:"all",kind:"all",tag:"all",q:"",sort:"curated",view:"all"};
  const hasAcademicFilters=()=>state.domain!=="all"||state.kind!=="all"||state.tag!=="all";
  const curated = [
    "fig-12","fig-18","fig-19","fig-25",
    "fig-69","fig-72","fig-76","fig-77","fig-50","fig-68",
    "fig-45","fig-46","fig-47","fig-48","fig-49","fig-51","fig-52","fig-53","fig-54","fig-55","fig-56","fig-57",
    "fig-58","fig-59","fig-60","fig-61","fig-62","fig-63","fig-64","fig-65","fig-66","fig-67","fig-70","fig-71",
    "fig-73","fig-74","fig-75","fig-78","fig-79","fig-80","fig-81","fig-82","fig-83","fig-84",
    "fig-44","fig-39","fig-40","fig-41","fig-42","fig-43","fig-29","fig-30","fig-31","fig-32","fig-33","fig-34","fig-35",
    "fig-36","fig-37","fig-38","fig-04","fig-07","fig-06","fig-13","fig-10","fig-14","fig-03","fig-11","fig-05",
    "fig-08","fig-09","fig-02","fig-01"
  ];
  const curatedAuthor = ["fig-102","fig-88","fig-108","fig-107","fig-90","fig-105","fig-86","fig-93","fig-94","fig-96"];
  const curatedLast = "fig-15";
  // Keep these three visually similar Sankey examples toward the end of curated browsing.
  const deferredCurated = new Set(["fig-151","fig-152","fig-153"]);
  const deferredRank = f => Number(deferredCurated.has(f.id));
  let filtered=[], shown=0, currentId=null, opener=null, aboutOpener=null, lazyIO=null;
  const PAGE=24, lb=$("#lightbox"), about=$("#about-modal");
  const collectionToggles=[...document.querySelectorAll("[data-collection-toggle]")];
  const galleries=["#gallery","#web-gallery","#curated-tail","#author-gallery"].map($);
  function browseGroup(f) {
    if(state.view!=="all")return 0;
    if(f.collection===AUTHOR_COLLECTION&&f.id!==PRIMARY_LEAD)return 3;
    if(state.sort!=="curated")return 0;
    if(f.id===curatedLast)return 2;
    return f.collection===WEB_COLLECTION?1:0;
  }
  const desktopMedia=typeof window.matchMedia==="function"?window.matchMedia("(min-width:981px)"):null;
  const wideMedia=typeof window.matchMedia==="function"?window.matchMedia("(min-width:1400px)"):null;
  const recentHome=()=>state.view==="all"&&state.sort==="curated"&&!hasAcademicFilters()&&!state.q;
  const homeLaneCount=()=>recentHome()?(wideMedia?.matches?3:desktopMedia?.matches?2:0):0;
  let homeLanes=[], homeLaneById=new Map();
  const scrollRoot=()=>desktopMedia?.matches?$("#main"):null;
  let pageIO=null;

  /* Filter/search behavior adapted from the original gallery; labels cover research disciplines. */
  function matches(f) {
    if(isCollection(f.collection)&&hasAcademicFilters())return false;
    if(state.domain!=="all"&&!f.domains.includes(state.domain))return false;
    if(state.kind!=="all"&&f.kind!==state.kind)return false;
    if(state.tag!=="all"&&!f.tags.includes(state.tag))return false;
    if(state.view==="saved"&&!saved.has(f.id))return false;
    return matchesSearch(f);
  }
  function matchesSearch(f) {
    if(!state.q)return true;
    const collectionKey=COLLECTION_LABELS[f.collection];
    const typeTerms=f.collection===WEB_COLLECTION?"网络图例 flowchart workflow framework templates":f.collection===AUTHOR_COLLECTION?"R语言 绘图模板 数据 代码 R code dataset":"";
    const hay=[f.title,f.titleEn,f.paperTitle,f.journal,f.authorCredit,f.sourcePlatform,f.sourceAuthor,f.sourceAuthorId,f.computerFileCode,f.sourceDocument,f.doi,f.paperCode,f.figureRef,f.figureRefZh,f.reason,f.reasonEn,f.observation,f.observationEn,f.note,...f.domains.flatMap(d=>DOMAINS[d]),...(KINDS[f.kind]||[]),...f.tags.flatMap(k=>[...TAGS[k],TAG_ALIASES[k]]),I18N.zh[collectionKey],I18N.en[collectionKey],typeTerms].filter(Boolean).join(" ").toLowerCase();
    return state.q.toLowerCase().split(/\s+/).every(token=>hay.includes(token));
  }
  function sorted(list) {
    const primaryBrowse=state.view==="all"||state.view===ACADEMIC_VIEW;
    const authorBrowse=state.view==="all"||state.view===AUTHOR_COLLECTION;
    const rank=f=>{
      if(primaryBrowse&&f.id===PRIMARY_LEAD)return -1;
      const order=authorBrowse&&f.collection===AUTHOR_COLLECTION?curatedAuthor:curated;
      const i=order.indexOf(f.id);
      return i<0?order.length+f.order:i;
    };
    const compare=state.sort==="title"?(a,b)=>(a.paperTitle||title(a)).localeCompare(b.paperTitle||title(b)):
      state.sort==="document"?(a,b)=>a.order-b.order:
      (a,b)=>Number(a.id===curatedLast)-Number(b.id===curatedLast)||deferredRank(a)-deferredRank(b)||rank(a)-rank(b);
    return list.slice().sort((a,b)=>browseGroup(a)-browseGroup(b)||compare(a,b));
  }
  function prioritizeHome(list, laneCount) {
    if(!recentHome())return list;
    const main=list.filter(f=>browseGroup(f)===0);
    const rest=list.filter(f=>browseGroup(f)!==0);
    // Keep the five original featured cards at the start of the main gallery.
    const opening=new Set([PRIMARY_LEAD,...curated.slice(0,4)]);
    const pinned=main.filter(f=>opening.has(f.id));
    const newest=items=>items.slice().sort((a,b)=>deferredRank(a)-deferredRank(b)||b.order-a.order);
    if(!laneCount)return [...pinned,...newest(main.filter(f=>!opening.has(f.id))),...rest];
    const left=main.slice(0,Math.ceil(main.length/laneCount));
    const leftIds=new Set(left.map(f=>f.id));
    const right=newest(main.filter(f=>!leftIds.has(f.id)));
    const lanes=[left,...Array.from({length:laneCount-1},(_,i)=>
      right.filter((_,j)=>j%(laneCount-1)===i))];
    const ordered=[];
    for(let i=0;i<Math.max(...lanes.map(lane=>lane.length));i++) {
      lanes.forEach((lane,column)=>{
        if(!lane[i])return;
        homeLaneById.set(lane[i].id,column);
        ordered.push(lane[i]);
      });
    }
    return [...ordered,...rest];
  }
  function makeChips(containerId,key,catalog) {
    const box=$(containerId);
    const values=["all",...Object.keys(catalog)];
    box.innerHTML=values.map(value=>{
      const n=value==="all" ? null : academicFigures.filter(f=>key==="kind"?f.kind===value:(key==="domain"?f.domains:f.tags).includes(value)).length;
      const selected=!isCollection(state.view)&&state[key]===value;
      return `<button type="button" class="chip${selected?" active":""}" data-filter="${key}" data-value="${value}" aria-pressed="${selected}">${escapeHtml(value==="all"?t("all"):label(catalog,value))}${n?`<span class="n">${n}</span>`:""}</button>`;
    }).join("");
  }
  function syncUi() {
    makeChips("#domain-chips","domain",DOMAINS);makeChips("#kind-chips","kind",KINDS);makeChips("#tag-chips","tag",TAGS);
    $("#search").value=state.q;$("#clear-search").hidden=!state.q;$("#sort").value=state.sort;
    for(const button of collectionToggles) {
      const key=button.dataset.collectionToggle;
      button.setAttribute("aria-pressed",String(state.view===key));
      button.querySelector(".collection-count").textContent=collections[key].length;
    }
    const browsing=state.view==="all"||state.view===ACADEMIC_VIEW;
    $("#nav-explore").classList.toggle("active",browsing);$("#nav-explore").setAttribute("aria-pressed",String(browsing));
    $("#nav-saved").classList.toggle("active",state.view==="saved");$("#nav-saved").setAttribute("aria-pressed",String(state.view==="saved"));
    const heading=COLLECTION_LABELS[state.view]||(state.view==="saved"?"gallery.saved":
      state.view===ACADEMIC_VIEW?(hasAcademicFilters()?"gallery.academic":"gallery.primary"):"gallery.all");
    $("#gallery-heading").textContent=t(heading);
    $("#saved-count").textContent=saved.size;
    const catalogs={domain:DOMAINS,kind:KINDS,tag:TAGS};
    const active=Object.keys(catalogs).filter(k=>state[k]!=="all");
    $("#active-filters").hidden=!active.length;
    $("#active-filters").innerHTML=active.map(k=>`<button class="filter-removal" type="button" data-filter="${k}" data-value="all">${escapeHtml(label(catalogs[k],state[k]))}<span aria-hidden="true">×</span><span class="sr-only">${t("reset")}</span></button>`).join("");
    $("#reset-filters").hidden=!active.length&&!state.q;
    $("#empty-title").textContent=t(state.view==="saved"&&!saved.size?"empty.savedTitle":"empty.title");
    $("#empty-text").textContent=t(state.view==="saved"&&!saved.size?"empty.savedText":"empty.text");
    document.querySelectorAll('[data-i18n="saved.local"]').forEach(el=>el.textContent=t(storageAvailable?"saved.local":"saved.unavailable"));
  }
  function cardHtml(f) {
    const detailPage=`figures/${encodeURIComponent(f.id)}/`;
    const isSaved=saved.has(f.id);
    const summary=lang==="zh"?(f.reason||f.observation):(f.reasonEn||f.observationEn);
    const inCollection=isCollection(f.collection);
    const kind=inCollection?t(COLLECTION_LABELS[f.collection]):label(KINDS,f.kind), domain=!inCollection&&f.domains.length?label(DOMAINS,f.domains[0]):"";
    const classLabel=[kind,domain].filter(Boolean).join(" · ");
    const classification=`<span>${escapeHtml(kind)}</span>`+(domain?`<span class="meta-dot" aria-hidden="true">·</span><span>${escapeHtml(domain)}</span>`:"");
    const paperAction=f.paper?`<a class="card-action-link" href="${escapeHtml(f.paper)}" target="_blank" rel="noopener noreferrer">${escapeHtml(t("lb.paper"))}${icon("arrow")}</a>`:"";
    if(f.sourceOnly) {
      const sourceLabel=lang==="zh"?"在出版社查看原图":"View figure at publisher";
      const figureLabel=lang==="zh"?(f.figureRefZh||"原文图例"):(f.figureRef||"Source figure");
      return `<article class="card source-reference-card" data-id="${f.id}">
        <a class="source-reference-panel" href="${escapeHtml(f.originalUrl)}" target="_blank" rel="noopener noreferrer"><span>${escapeHtml(figureLabel)} · ${escapeHtml(f.journal||"")}</span><strong>${sourceLabel} ↗</strong></a>
        <div class="card-body"><div class="card-words"><h3 class="card-title"><a class="title-button" href="${detailPage}" data-open="${f.id}">${escapeHtml(title(f))}</a></h3><p class="card-reason">${escapeHtml(summary)}</p><p class="card-classification" title="${escapeHtml(classLabel)}">${classification}</p></div><div class="card-actions">${paperAction}<div class="card-icon-actions"><button class="bookmark-button${isSaved?" is-saved":""}" data-save="${f.id}" type="button" aria-pressed="${isSaved}" aria-label="${t(isSaved?"unsave":"save")}">${icon("bookmark")}</button></div></div></div>
      </article>`;
    }
    const originalHref=f.previewOnly?f.originalUrl:f.image;
    const previewCredit=f.previewOnly?`<p class="card-classification"><a href="${escapeHtml(f.paper)}" target="_blank" rel="noopener noreferrer">${escapeHtml([f.authorCredit,f.journal,f.year,lang==="zh"?f.figureRefZh:f.figureRef].filter(Boolean).join(" · "))}</a></p>`:"";
    const downloadAction=f.previewOnly?"":`<a class="download-button" href="${escapeHtml(f.image)}" download="${escapeHtml(downloadName(f))}" aria-label="${escapeHtml(t("download"))}" title="${escapeHtml(t("download"))}">${icon("download")}</a>`;
    return `<article class="card" data-id="${f.id}">
      <a class="image-open" href="${detailPage}" data-open="${f.id}" aria-label="${escapeHtml(t("view",{title:title(f)}))}"><span class="img-slot" style="aspect-ratio:${f.width}/${f.height}"><img class="card-img" data-src="${escapeHtml(f.thumbnail)}" data-srcset="${escapeHtml(f.thumbnail)} 1x, ${escapeHtml(f.image)} 2x" width="${f.width}" height="${f.height}" alt="${escapeHtml(title(f))}" decoding="async"><span class="card-image-number">FIG. ${String(f.order).padStart(2,"0")}</span></span></a>
      <div class="card-body"><div class="card-words"><h3 class="card-title"><a class="title-button" href="${detailPage}" data-open="${f.id}">${escapeHtml(title(f))}</a></h3><p class="card-reason">${escapeHtml(summary)}</p><p class="card-classification" title="${escapeHtml(classLabel)}">${classification}</p>${previewCredit}</div><div class="card-actions"><a class="card-action-link" href="${escapeHtml(originalHref)}" target="_blank" rel="noopener noreferrer">${escapeHtml(t("lb.original"))}${icon("arrow")}</a>${paperAction}<div class="card-icon-actions"><button class="bookmark-button${isSaved?" is-saved":""}" data-save="${f.id}" type="button" aria-pressed="${isSaved}" aria-label="${t(isSaved?"unsave":"save")}">${icon("bookmark")}</button>${downloadAction}</div></div></div>
    </article>`;
  }
  /* Original gallery lazy loading, with local thumbnails and no external image requests. */
  function wireImg(img) {
    const slot=img.parentElement;
    const loaded=()=>{img.classList.add("loaded");slot.classList.add("loaded");};
    const load=()=>{if(img.dataset.srcset)img.srcset=img.dataset.srcset;img.src=img.dataset.src;};
    img.addEventListener("load",loaded,{once:true});
    img.addEventListener("error",()=>{slot.classList.add("img-failed");},{once:true});
    if("IntersectionObserver" in window) {
      if(!lazyIO)lazyIO=new IntersectionObserver(entries=>entries.forEach(en=>{if(en.isIntersecting){const im=en.target;if(im.dataset.src&&!im.getAttribute("src")){if(im.dataset.srcset)im.srcset=im.dataset.srcset;im.src=im.dataset.src;}lazyIO.unobserve(im);}}),{root:scrollRoot(),rootMargin:"1200px 0px"});
      lazyIO.observe(img);
    } else load();
  }
  function appendCards(container, items) {
    container.insertAdjacentHTML("beforeend",items.map(cardHtml).join(""));
    container.querySelectorAll(".card-img:not([data-wired])").forEach(img=>{img.dataset.wired="1";wireImg(img);});
  }
  function appendChunk() {
    const slice=filtered.slice(shown,shown+PAGE);
    // Separate grids keep the groups in order across masonry columns.
    galleries.forEach((container,group)=>{
      const cards=slice.filter(f=>browseGroup(f)===group);
      if(!cards.length)return;
      container.hidden=false;
      if(group===0&&homeLanes.length) {
        homeLanes.forEach((lane,i)=>appendCards(lane,cards.filter(f=>homeLaneById.get(f.id)===i)));
      } else appendCards(container,cards);
    });
    shown+=slice.length;
    const atEnd=shown>=filtered.length;
    $("#sentinel").hidden=atEnd;
    $("#end-hint").hidden=!atEnd||!filtered.length;
    $("#end-hint").textContent=t("end",{n:filtered.length});
  }
  function render(updateUrl=true) {
    if(lazyIO){lazyIO.disconnect();lazyIO=null;}
    const catalog=isCollection(state.view)?collections[state.view]:
      state.view===ACADEMIC_VIEW?(hasAcademicFilters()?academicFigures:primaryFigures):figures;
    const laneCount=homeLaneCount();
    homeLaneById=new Map();
    filtered=prioritizeHome(sorted(catalog.filter(matches)),laneCount);
    galleries.forEach((container,group)=>{container.replaceChildren();container.hidden=group!==0;});
    const mainGallery=galleries[0];
    mainGallery.classList.toggle("home-lanes",laneCount>0);
    if(laneCount)mainGallery.style.setProperty("--home-lanes",laneCount);
    else mainGallery.style.removeProperty("--home-lanes");
    homeLanes=Array.from({length:laneCount},()=>{
      const lane=document.createElement("div");
      lane.className="home-lane";
      mainGallery.append(lane);
      return lane;
    });
    shown=0;
    $("#empty").hidden=filtered.length>0;$("#result-count").textContent=t("count",{n:filtered.length,total:catalog.length});
    syncUi();appendChunk();if(updateUrl){if(scrollRoot())$("#main").scrollTop=0;writeUrl("replaceState",location.hash);}
  }
  function setupPageObserver() {
    if(pageIO)pageIO.disconnect();
    if("IntersectionObserver" in window) {
      pageIO=new IntersectionObserver(entries=>{if(entries.some(e=>e.isIntersecting)&&!$("#sentinel").hidden)appendChunk();},{root:scrollRoot(),rootMargin:"700px"});
      pageIO.observe($("#sentinel"));
    }
  }
  function loadMoreOnScroll() {
    const root=scrollRoot(),bottom=root?root.getBoundingClientRect().bottom:window.innerHeight;
    if(!$("#sentinel").hidden&&$("#sentinel").getBoundingClientRect().top<bottom+700)appendChunk();
  }
  setupPageObserver();
  if(!("IntersectionObserver" in window)) {
    window.addEventListener("scroll",loadMoreOnScroll,{passive:true});
    $("#main").addEventListener("scroll",loadMoreOnScroll,{passive:true});
  }
  for(const media of [desktopMedia,wideMedia].filter(Boolean)) {
    const changeLayout=()=>{setupPageObserver();render(false);};
    if(media.addEventListener)media.addEventListener("change",changeLayout);
    else if(media.addListener)media.addListener(changeLayout);
  }

  /* Shareable URL state adapted from the original gallery. Unknown parameters are preserved. */
  function queryString() {
    const p=new URLSearchParams(location.search);["d","p","h","q","s","view"].forEach(k=>p.delete(k));
    if(state.domain!=="all")p.set("d",state.domain);if(state.kind!=="all")p.set("p",state.kind);if(state.tag!=="all")p.set("h",state.tag);
    if(state.q)p.set("q",state.q);if(state.sort!=="curated")p.set("s",state.sort);if(state.view!=="all")p.set("view",state.view);return p.toString();
  }
  function writeUrl(method,hash="") { const q=queryString();try{history[method](null,"",location.pathname+(q?"?"+q:"")+hash);}catch(_){} }
  function figureHash() { const m=/^#f=([A-Za-z0-9._-]+)$/.exec(location.hash);return m?m[1]:null; }
  function readUrlState() {
    const p=new URLSearchParams(location.search);
    state.domain=Object.hasOwn(DOMAINS,p.get("d"))?p.get("d"):"all";state.kind=Object.hasOwn(KINDS,p.get("p"))?p.get("p"):"all";state.tag=Object.hasOwn(TAGS,p.get("h"))?p.get("h"):"all";
    state.q=(p.get("q")||"").slice(0,500);state.sort=["curated","document","title"].includes(p.get("s"))?p.get("s"):"curated";
    const view=p.get("view");
    state.view=isCollection(view)||view===ACADEMIC_VIEW?view:p.get("h")===WEB_COLLECTION?WEB_COLLECTION:view==="saved"?"saved":"all";
    if(isCollection(state.view))state.domain=state.kind=state.tag="all";
  }
  function navigationFigures() {
    if(filtered.some(f=>f.id===currentId))return filtered;
    const current=figures.find(f=>f.id===currentId);
    return sorted(isCollection(current?.collection)?collections[current.collection]:academicFigures);
  }
  function figureLink(f) {
    const figure=new URL("./",location.href);
    figure.hash="f="+f.id;
    return figure.href;
  }
  function takedownContact(f) {
    const issue=new URL("https://github.com/watermelon-2026/figure-atlas/issues/new");
    const vars={id:f.id,figure:figureLink(f)};
    issue.searchParams.set("title",t("lb.takedownIssue",vars));
    issue.searchParams.set("body",t("lb.takedownIssueBody",vars));
    return issue.href;
  }
  function vectorContact(f) {
    const vars={code:f.computerFileCode,figure:figureLink(f)};
    const subject=encodeURIComponent(t("lb.vectorIssue",vars));
    const body=encodeURIComponent(t("lb.vectorIssueBody",vars).replace(/\n/g,"\r\n"));
    return `mailto:${VECTOR_EMAIL}?subject=${subject}&body=${body}`;
  }
  function detailLink(selector, href) {
    const a=$(selector);
    a.hidden=!href;
    if(href) a.href=href;
    else a.removeAttribute("href");
  }
  function setFigureContent(f) {
    currentId=f.id;const sourceOnly=Boolean(f.sourceOnly);
    $("#lb-img").hidden=sourceOnly;
    if(sourceOnly) $("#lb-img").removeAttribute("src"); else $("#lb-img").src=f.image;
    $("#lb-img").alt=title(f);$("#lb-title").textContent=title(f);
    $("#lb-source-only").hidden=!sourceOnly;
    $("#lb-source-only span").textContent=lang==="zh"?"原图由出版社提供":"Original figure at publisher";
    $("#lb-source-only strong").textContent=lang==="zh"?"在出版社查看原图 ↗":"View figure at publisher ↗";
    if(sourceOnly) $("#lb-source-only").href=f.originalUrl; else $("#lb-source-only").removeAttribute("href");
    $("#lb-selection").hidden=!f.reason;
    $("#lb-reason").textContent=lang==="en"?(f.reasonEn||f.reason||""):(f.reason||"");$("#lb-observation").textContent=lang==="zh"?f.observation:f.observationEn;
    const inCollection=isCollection(f.collection);
    $("#lb-badges").innerHTML=inCollection?`<span class="badge">${escapeHtml(t(COLLECTION_LABELS[f.collection]))}</span>`:
      `<span class="badge kind-${f.kind}">${escapeHtml(label(KINDS,f.kind))}</span>`+f.domains.map(d=>`<span class="badge">${escapeHtml(label(DOMAINS,d))}</span>`).join("");
    $("#lb-design").hidden=inCollection||!f.tags.length;
    $("#lb-tags").innerHTML=f.tags.map(k=>`<span>${escapeHtml(label(TAGS,k))}</span>`).join("");
    const web=f.sourceType==="web", author=f.sourceType==="author", code=f.computerFileCode;
    $("#lb-web-source").hidden=!web;$("#lb-paper-source").hidden=web||author;
    $("#lb-web-credit").textContent=web?(f.sourceAuthor?(f.sourceAuthorId?t("lb.webCredit",{author:f.sourceAuthor,id:f.sourceAuthorId}):[f.sourcePlatform,f.sourceAuthor].filter(Boolean).join(" · ")):t(f.sourcePlatform==="小红书"?"lb.webUnknown":"lb.webUnspecified")):"";
    $("#lb-web-link span").textContent=lang==="zh"?"查看来源文章":"View source article";
    detailLink("#lb-web-link",web?f.sourceUrl:null);
    detailLink("#lb-takedown-contact",web&&!f.sourceAuthor?takedownContact(f):null);
    $("#lb-vector").hidden=!code;
    $("#lb-vector-number").textContent=code?t("lb.vectorNumber",{code}):"";
    $("#lb-vector-email").textContent=code?VECTOR_EMAIL:"";
    detailLink("#lb-vector-contact",code?vectorContact(f):null);
    $("#lb-paper-title").textContent=f.paperTitle||"";const figureRef=lang==="zh"?(f.figureRefZh||f.figureRef):f.figureRef;
    const hasResources=author&&Boolean(f.dataFile&&f.codeFile);
    const pythonFile=hasResources?f.pythonFile:null;
    $("#lb-resources").hidden=!hasResources;
    $("#lb-resources-title").textContent=t(pythonFile?"lb.resourcesWithPython":"lb.resources");
    $("#lb-resource-issue").textContent=hasResources?t("lb.resourceIssue",{issue:figureRef}):"";
    detailLink("#lb-data-download",hasResources?f.dataFile:null);
    detailLink("#lb-code-download",hasResources?f.codeFile:null);
    detailLink("#lb-python-download",pythonFile);
    const resourceNote=hasResources?(lang==="en"?f.resourceNoteEn:f.resourceNote):"";
    $("#lb-resource-note").hidden=!resourceNote;
    $("#lb-resource-note").textContent=resourceNote||"";
    $("#lb-identifier").textContent=[figureRef,f.doi?"DOI: "+f.doi:(f.paperCode?t("paperCode")+": "+f.paperCode:"")].filter(Boolean).join(" · ");
    $("#lb-license").textContent=lang==="en"?(f.licenseNoteEn||f.licenseNote||""):(f.licenseNote||"");
    $("#lb-license-label").textContent=t(f.licenseVerified?"lb.licenseVerified":"lb.licenseLabel");
    $("#lb-credit").hidden=!f.authorCredit;$("#lb-credit").textContent=[f.authorCredit,f.year&&f.journal?`${f.journal} (${f.year})`:f.journal].filter(Boolean).join(" · ");
    $("#lb-license-links").hidden=!f.licenseSource&&!f.licenseUrl;
    detailLink("#lb-license-source",f.licenseSource);
    detailLink("#lb-license-url",f.licenseUrl);
    $("#lb-verification").hidden=!f.licenseVerified;$("#lb-verification").textContent=f.licenseVerified?t("lb.verifiedAt",{date:f.verifiedAt}):"";
    $("#lb-document-note").hidden=!f.note;$("#lb-document-note").textContent=lang==="en"?(f.noteEn||f.note||""):(f.note||"");
    detailLink("#lb-paper",f.paper);detailLink("#lb-original",f.previewOnly?f.originalUrl:sourceOnly?null:f.image);
    detailLink("#lb-download",sourceOnly||f.previewOnly?null:f.image);
    if(sourceOnly||f.previewOnly) $("#lb-download").removeAttribute("download"); else $("#lb-download").setAttribute("download",downloadName(f));
    const isSaved=saved.has(f.id);$("#lb-save").setAttribute("aria-pressed",String(isSaved));$("#lb-save span").textContent=t(isSaved?"lb.saved":"lb.save");
    const list=navigationFigures(), i=list.findIndex(x=>x.id===f.id);$("#lb-position").textContent=`${String(i+1).padStart(2,"0")} / ${list.length}`;$("#lb-prev").disabled=i<=0;$("#lb-next").disabled=i>=list.length-1;
    $(".figure-meta").scrollTop=0;$(".figure-content").scrollTop=0;
  }
  function openFigure(id,updateUrl=true) {
    const f=figures.find(f=>f.id===id);if(!f)return;
    if(lb.hidden)opener=document.activeElement;
    setFigureContent(f);lb.hidden=false;$("#page-shell").inert=true;document.body.style.overflow="hidden";
    if(updateUrl)writeUrl("pushState","#f="+id);$("#lb-close").focus({preventScroll:true});
  }
  function closeFigure(updateUrl=true) {
    if(lb.hidden)return;lb.hidden=true;currentId=null;$("#page-shell").inert=!about.hidden;document.body.style.overflow=about.hidden?"":"hidden";
    if(updateUrl)writeUrl("replaceState","");if(opener?.isConnected)opener.focus({preventScroll:true});else $("#nav-explore").focus({preventScroll:true});
  }
  function navigateFigure(step) {
    if(!currentId)return;const list=navigationFigures(),i=list.findIndex(f=>f.id===currentId),next=list[i+step];
    if(next){setFigureContent(next);writeUrl("replaceState","#f="+next.id);}
  }
  function openAbout() {aboutOpener=document.activeElement;about.hidden=false;$("#page-shell").inert=true;document.body.style.overflow="hidden";$("#about-close").focus();}
  function closeAbout() {about.hidden=true;$("#page-shell").inert=!lb.hidden;document.body.style.overflow=lb.hidden?"":"hidden";if(aboutOpener?.isConnected)aboutOpener.focus();}
  function toggleSaved(id) {
    if(!figures.some(f=>f.id===id))return;
    const wasSaved=saved.has(id);wasSaved?saved.delete(id):saved.add(id);persist("figure-atlas-saved",JSON.stringify([...saved]));
    if(state.view==="saved")render();else {
      $("#saved-count").textContent=saved.size;
      document.querySelectorAll(`[data-save="${id}"]`).forEach(btn=>{btn.classList.toggle("is-saved",!wasSaved);btn.setAttribute("aria-pressed",String(!wasSaved));btn.setAttribute("aria-label",t(wasSaved?"save":"unsave"));});
    }
    if(currentId===id)setFigureContent(figures.find(f=>f.id===id));
    document.querySelectorAll('[data-i18n="saved.local"]').forEach(el=>el.textContent=t(storageAvailable?"saved.local":"saved.unavailable"));
    toast(t(wasSaved?"saved.removed":"saved.added"));
  }
  let toastTimer;
  function toast(message) {clearTimeout(toastTimer);$("#toast").textContent=message;$("#toast").hidden=false;toastTimer=setTimeout(()=>$("#toast").hidden=true,2600);}
  async function copyText(value) {
    try {if(navigator.clipboard?.writeText){await navigator.clipboard.writeText(value);return true;}}catch(_){}
    const area=document.createElement("textarea");area.value=value;area.setAttribute("readonly","");area.style.cssText="position:fixed;opacity:0;pointer-events:none;";
    const focus=document.activeElement;document.body.appendChild(area);area.select();let ok=false;try{ok=document.execCommand("copy");}catch(_){}area.remove();focus?.focus({preventScroll:true});return ok;
  }
  function resetFilters() {
    state.domain=state.kind=state.tag="all";state.q="";
    if(state.view===ACADEMIC_VIEW)state.view="all";
    render();
  }
  function setView(view) {state.view=view;state.domain=state.kind=state.tag="all";state.q="";render();}
  function localize() {
    document.documentElement.lang=lang==="zh"?"zh-CN":"en";document.title=[t("hero.title"),t("hero.accent")].join(lang==="zh"?"":" ");
    document.querySelectorAll("[data-i18n]").forEach(el=>el.textContent=t(el.dataset.i18n));document.querySelectorAll("[data-i18n-ph]").forEach(el=>el.placeholder=t(el.dataset.i18nPh));
    $("#lang-toggle").innerHTML=(lang==="zh"?"EN":"中文")+' <span aria-hidden="true">↗</span>';$("#lang-toggle").setAttribute("aria-label",lang==="zh"?"Switch to English":"切换到中文");
    $("#lb-prev").setAttribute("aria-label",t("prev"));$("#lb-next").setAttribute("aria-label",t("next"));$("#lb-close").setAttribute("aria-label",t("close"));$("#about-close").setAttribute("aria-label",t("close"));$("#search").setAttribute("aria-label",t("search.ph"));
    $("#lb-download").setAttribute("aria-label",t("download"));$("#lb-download").setAttribute("title",t("download"));
    render(false);if(currentId)setFigureContent(figures.find(f=>f.id===currentId));
  }
  function route() {readUrlState();render(false);const id=figureHash();if(id&&figures.some(f=>f.id===id))openFigure(id,false);else closeFigure(false);}
  let qTimer;
  document.addEventListener("click",e=>{
    const open=e.target.closest("[data-open]");
    if(open) {
      if(e.defaultPrevented||e.button!==0||e.metaKey||e.ctrlKey||e.shiftKey||e.altKey)return;
      e.preventDefault();
      openFigure(open.dataset.open);
      return;
    }
    const save=e.target.closest("[data-save]");if(save){toggleSaved(save.dataset.save);return;}
    const chip=e.target.closest("[data-filter]");
    if(chip){
      const {filter,value}=chip.dataset;
      if(isCollection(state.view)){
        clearTimeout(qTimer);
        state.view=value==="all"?"all":ACADEMIC_VIEW;
        state.q="";
      }
      state[filter]=value;
      if(state.view===ACADEMIC_VIEW&&value==="all"&&!hasAcademicFilters())state.view="all";
      render();return;
    }
    const close=e.target.closest("[data-close]");if(close){close.dataset.close==="figure"?closeFigure():closeAbout();return;}
  });
  $("#search").addEventListener("input",()=>{clearTimeout(qTimer);state.q=$("#search").value.trim();$("#clear-search").hidden=!state.q;qTimer=setTimeout(render,150);});
  $("#clear-search").addEventListener("click",()=>{clearTimeout(qTimer);state.q="";render();$("#search").focus();});
  $("#sort").addEventListener("change",e=>{state.sort=e.target.value;render();});
  $("#reset-filters").addEventListener("click",resetFilters);$("#reset-all").addEventListener("click",()=>{state.view="all";resetFilters();});
  $("#nav-explore").addEventListener("click",()=>setView("all"));$("#nav-saved").addEventListener("click",()=>setView("saved"));
  for(const button of collectionToggles) {
    const key=button.dataset.collectionToggle;
    button.addEventListener("click",()=>setView(state.view===key?"all":key));
  }
  $("#random-figure").addEventListener("click",()=>{if(!filtered.length){toast(t("noResults"));return;}const candidates=filtered.length>1?filtered.filter(f=>f.id!==currentId):filtered;openFigure(candidates[Math.floor(Math.random()*candidates.length)].id);});
  $("#about-open").addEventListener("click",openAbout);$("#about-footer").addEventListener("click",openAbout);$("#about-close").addEventListener("click",closeAbout);
  $("#lb-close").addEventListener("click",()=>closeFigure());$("#lb-prev").addEventListener("click",()=>navigateFigure(-1));$("#lb-next").addEventListener("click",()=>navigateFigure(1));
  $("#lb-save").addEventListener("click",()=>toggleSaved(currentId));
  $("#lb-share").addEventListener("click",async()=>{if(!currentId)return;const url=new URL(location.href);url.hash="f="+currentId;if(url.searchParams.get("view")==="saved")url.searchParams.delete("view");toast(t(await copyText(url.href)?"copied":"copyFailed"));});
  $("#lang-toggle").addEventListener("click",()=>{lang=lang==="zh"?"en":"zh";persist("figure-atlas-language",lang);localize();});
  document.addEventListener("keydown",e=>{
    const dialog=!about.hidden?about:!lb.hidden?lb:null;
    if(e.key==="Escape"&&dialog){e.preventDefault();dialog===about?closeAbout():closeFigure();return;}
    if(dialog) {
      if(dialog===lb&&!/^(INPUT|TEXTAREA)$/.test(e.target.tagName)){if(e.key==="ArrowLeft"){e.preventDefault();navigateFigure(-1);}if(e.key==="ArrowRight"){e.preventDefault();navigateFigure(1);}}
      if(e.key==="Tab") {
        const controls=Array.from(dialog.querySelectorAll('a[href],button:not([disabled]),input,select,textarea')).filter(el=>!el.hidden);
        const first=controls[0],last=controls[controls.length-1];
        if(!first){e.preventDefault();return;}if(e.shiftKey&&document.activeElement===first){e.preventDefault();last.focus();}else if(!e.shiftKey&&document.activeElement===last){e.preventDefault();first.focus();}
      }
      return;
    }
    if(e.key==="/"&&!/^(INPUT|TEXTAREA|SELECT)$/.test(e.target.tagName)){e.preventDefault();$("#search").focus();}
  });
  window.addEventListener("popstate",route);window.addEventListener("hashchange",route);
  window.addEventListener("storage",e=>{if(e.key!=="figure-atlas-saved")return;try{const raw=JSON.parse(e.newValue||"[]");saved=new Set(Array.isArray(raw)?raw.filter(id=>figures.some(f=>f.id===id)):[]);render(false);if(currentId)setFigureContent(figures.find(f=>f.id===currentId));}catch(_){} });
  $("#stat-figures").textContent=figures.length;$("#stat-papers").textContent=collectionStats.papers;$("#stat-types").textContent=new Set(academicFigures.map(f=>f.kind)).size;
  readUrlState();localize();const initial=figureHash();if(initial)openFigure(initial,false);
})();
