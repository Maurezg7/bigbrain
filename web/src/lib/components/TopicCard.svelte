<script lang="ts">
	import type { TopicSummary } from '#lib/api.ts';
	import { progress } from '#lib/progress.svelte.ts';

	let { topic, areaTitle = '' }: { topic: TopicSummary; areaTitle?: string } = $props();
</script>

<a class="card" href="/{topic.area}/{encodeURIComponent(topic.slug)}">
	<div class="meta">
		<span>{areaTitle ? `${areaTitle} · ${topic.branch}` : topic.branch}</span>
		<span>
			{#if progress.has(topic.area, topic.slug)}<b>✓ Leído · </b>{/if}{topic.minutes} min
		</span>
	</div>
	<h3>{topic.title}</h3>
	<p>{topic.summary}</p>
	<div class="foot">
		<span class="chip level">{topic.level}</span>
		{#each topic.tags.slice(0, 3) as tag (tag)}
			<span class="chip">{tag}</span>
		{/each}
	</div>
</a>

<style>
	.card {
		display: flex;
		flex-direction: column;
		gap: 0.5rem;
		height: 100%;
		padding: 1.1rem 1.2rem;
		background: var(--bg-card);
		border: 2px solid var(--border);
		transition:
			border-color 0.12s,
			transform 0.12s,
			box-shadow 0.12s;
	}
	.card:hover {
		border-color: var(--edge);
		transform: translate(-2px, -2px);
		box-shadow: 5px 5px 0 var(--area, var(--accent));
	}
	.meta {
		display: flex;
		justify-content: space-between;
		gap: 1rem;
		color: var(--text-faint);
		font-family: var(--mono);
		font-size: 0.72rem;
		text-transform: uppercase;
	}
	b {
		color: #4ade80;
		font-weight: 700;
	}
	h3 {
		margin: 0;
		font-family: var(--font);
		font-size: 1.05rem;
		font-weight: 700;
		letter-spacing: 0;
		line-height: 1.3;
		text-transform: none;
	}
	p {
		flex: 1;
		margin: 0;
		color: var(--text-dim);
		font-size: 0.92rem;
	}
	.foot {
		display: flex;
		flex-wrap: wrap;
		gap: 0.35rem;
		margin-top: 0.3rem;
	}
	.level {
		border-color: var(--area, var(--accent));
		color: var(--area, var(--accent));
	}
</style>
