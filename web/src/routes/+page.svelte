<script lang="ts">
	import SearchBox from '#lib/components/SearchBox.svelte';
	import { progress } from '#lib/progress.svelte.ts';
	import type { PageProps } from './$types';

	let { data }: PageProps = $props();
	let total = $derived(data.areas.reduce((n, a) => n + a.topic_count, 0));
	let branches = $derived(data.areas.reduce((n, a) => n + a.branches.length, 0));

	const MAX_BRANCHES = 6;
	const FEATURES = [
		['Teoría clara', 'Cada tema arranca de la idea y llega a la fórmula, sin saltos.'],
		['Ejemplos resueltos', 'Problemas tipo de parcial y final, paso a paso.'],
		['Figuras y fórmulas', 'Diagramas propios y notación matemática bien escrita.'],
		['Tu avance', 'Marcá los temas leídos y retomá donde dejaste.']
	];
</script>

<svelte:head>
	<title>BigBrain · Todo el conocimiento universitario, bien explicado</title>
	<meta
		name="description"
		content="Matemáticas, física, química, ingeniería electromecánica, software, informática e idiomas explicados paso a paso."
	/>
</svelte:head>

<section class="hero container">
	<p class="eyebrow">Enciclopedia universitaria</p>
	<h1>Todo lo que necesitás aprender, <span>explicado de verdad</span>.</h1>
	<p class="lead">
		Matemáticas, física, química, ingeniería, software, informática e idiomas: teoría clara,
		fórmulas, figuras y ejemplos resueltos para cualquier carrera.
	</p>
	<div class="search"><SearchBox large /></div>
	<dl class="stats">
		<div><dt>{data.areas.length}</dt><dd>áreas</dd></div>
		<div><dt>{branches}</dt><dd>ramas</dd></div>
		<div><dt>{total}</dt><dd>temas</dd></div>
	</dl>
</section>

<section class="container features">
	{#each FEATURES as [title, text] (title)}
		<div>
			<h3>{title}</h3>
			<p>{text}</p>
		</div>
	{/each}
</section>

<section class="container">
	<h2>Áreas de estudio</h2>
	<div class="grid">
		{#each data.areas as area (area.slug)}
			<a class="area" href="/{area.slug}" style:--area={area.color}>
				<div class="symbol" aria-hidden="true">{area.symbol}</div>
				<h3>{area.title}</h3>
				<p>{area.description}</p>
				<ul>
					{#each area.branches.slice(0, MAX_BRANCHES) as branch (branch)}
						<li class="chip">{branch}</li>
					{/each}
					{#if area.branches.length > MAX_BRANCHES}
						<li class="chip more">+{area.branches.length - MAX_BRANCHES} ramas</li>
					{/if}
				</ul>
				{#if progress.count(area.slug)}
					<div class="bar" aria-hidden="true">
						<div style:width="{(100 * progress.count(area.slug)) / area.topic_count}%"></div>
					</div>
				{/if}
				<span class="count">
					{#if progress.count(area.slug)}{progress.count(area.slug)} de {/if}{area.topic_count} temas{#if progress.count(area.slug)}
						leídos{/if} →
				</span>
			</a>
		{/each}
	</div>
</section>

<style>
	.hero {
		padding: 5rem 0 3.5rem;
		text-align: center;
		border-bottom: 3px solid var(--edge);
	}
	h1 {
		max-width: 18ch;
		margin: 0.6rem auto 1rem;
		font-size: clamp(2.2rem, 6vw, 3.8rem);
	}
	h1 span {
		padding: 0 0.15em;
		background: var(--accent);
		color: var(--accent-fg);
	}
	.lead {
		max-width: 58ch;
		margin: 0 auto 2rem;
		color: var(--text-dim);
		font-size: 1.1rem;
	}
	.search {
		max-width: 36rem;
		margin: 0 auto;
	}
	.stats {
		display: flex;
		justify-content: center;
		gap: 0;
		margin: 2rem auto 0;
		width: fit-content;
		border: 2px solid var(--edge);
	}
	.stats div {
		padding: 0.5rem 2rem;
		border-left: 2px solid var(--edge);
	}
	.stats div:first-child {
		border-left: 0;
	}
	dt {
		font-family: var(--display);
		font-size: 1.8rem;
		line-height: 1.1;
		color: var(--accent);
	}
	dd {
		margin: 0;
		color: var(--text-faint);
		font-family: var(--mono);
		font-size: 0.78rem;
		text-transform: uppercase;
		letter-spacing: 0.08em;
	}
	.features {
		display: grid;
		grid-template-columns: repeat(auto-fit, minmax(220px, 1fr));
		gap: 1rem;
		margin-block: 3rem;
	}
	.features div {
		padding: 1rem 1.2rem;
		background: var(--bg-card);
		border: 2px solid var(--border);
	}
	.features h3 {
		margin: 0 0 0.3rem;
		font-size: 0.95rem;
	}
	.features p {
		margin: 0;
		color: var(--text-dim);
		font-size: 0.9rem;
	}
	.more {
		border-style: dashed;
		color: var(--area);
	}
	.bar {
		height: 8px;
		overflow: hidden;
		background: var(--bg-raised);
		border: 1px solid var(--border);
	}
	.bar div {
		height: 100%;
		background: var(--area);
	}
	h2 {
		margin: 0 0 1.2rem;
		font-size: 1.4rem;
	}
	h2::after {
		content: '';
		display: block;
		width: 3rem;
		height: 4px;
		margin-top: 0.4rem;
		background: var(--accent);
	}
	.grid {
		display: grid;
		grid-template-columns: repeat(auto-fill, minmax(300px, 1fr));
		gap: 1.2rem;
	}
	.area {
		display: flex;
		flex-direction: column;
		gap: 0.6rem;
		padding: 1.4rem;
		background: var(--bg-card);
		border: 2px solid var(--edge);
		box-shadow: 6px 6px 0 rgb(255 255 255 / 0.08);
		transition:
			transform 0.12s,
			box-shadow 0.12s;
	}
	.area:hover {
		transform: translate(-3px, -3px);
		box-shadow: 9px 9px 0 var(--area);
	}
	.symbol {
		display: grid;
		place-items: center;
		width: 2.8rem;
		height: 2.8rem;
		background: var(--area);
		color: var(--accent-fg);
		font-size: 1.4rem;
		font-weight: 900;
	}
	h3 {
		margin: 0.2rem 0 0;
		font-size: 1.25rem;
	}
	.area p {
		margin: 0;
		color: var(--text-dim);
		font-size: 0.93rem;
	}
	ul {
		display: flex;
		flex: 1;
		flex-wrap: wrap;
		align-content: flex-start;
		gap: 0.35rem;
		margin: 0.2rem 0;
		padding: 0;
		list-style: none;
	}
	.count {
		color: var(--area);
		font-family: var(--mono);
		font-size: 0.85rem;
		font-weight: 700;
		text-transform: uppercase;
		letter-spacing: 0.05em;
	}
</style>
