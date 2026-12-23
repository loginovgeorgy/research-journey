"""Train the draft's architectures on synthetic sections and compare them.

As in the draft: train on 96x96 patches, test on 128x128.
"""
import argparse
import json
import time
from pathlib import Path

import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
import numpy as np
import torch
from torch import nn

from faultnet import models
from faultnet.metrics import scores, ssim
from faultnet.seismic import make_dataset

HERE = Path(__file__).resolve().parent
RESULTS = HERE / 'results'
ARCHITECTURES = {'Dense': models.Dense, 'CNN': models.PlainCNN,
                 'AE': models.AutoEncoder, 'AE multi-scale': models.MultiScaleAE}


def train(model, images, labels, epochs, batch=16, lr=1e-3, log=print):
    x = torch.from_numpy(images)[:, None]
    y = torch.from_numpy(labels).long()
    loss_fn = nn.CrossEntropyLoss(weight=torch.tensor([0.25, 1.0]))   # draft's class weights
    opt = torch.optim.Adam(model.parameters(), lr=lr)
    sched = torch.optim.lr_scheduler.OneCycleLR(
        opt, max_lr=lr * 3, epochs=epochs, steps_per_epoch=int(np.ceil(len(x) / batch)))
    for epoch in range(epochs):
        model.train()
        total, t0 = 0.0, time.time()
        for idx in torch.randperm(len(x)).split(batch):
            opt.zero_grad()
            loss = loss_fn(model(x[idx]), y[idx])
            loss.backward()
            opt.step()
            sched.step()
            total += loss.item() * len(idx)
        log(f'  epoch {epoch + 1:2d}/{epochs}  loss {total / len(x):.4f}  {time.time() - t0:.0f}s')
    return model


def evaluate(prob, labels, threshold=0.5):
    rows = []
    for p, t in zip(prob, labels):
        pred = p > threshold
        rows.append({**scores(t, pred), 'ssim': ssim(t, pred)})
    return rows


def pr_curve(prob, labels):
    out = []
    for th in np.linspace(0.05, 0.95, 19):
        s = scores(labels, prob > th)
        out.append((s['recall'], s['precision']))
    return np.array(out)


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--train', type=int, default=3000)
    parser.add_argument('--test', type=int, default=200)
    parser.add_argument('--epochs', type=int, default=12)
    parser.add_argument('--seed', type=int, default=0)
    parser.add_argument('--evaluate-only', action='store_true',
                        help='use the weights saved by a previous run')
    args = parser.parse_args()

    torch.manual_seed(args.seed)
    RESULTS.mkdir(exist_ok=True)
    weights = HERE / 'weights'
    log = lambda s: print(s, flush=True)

    config = weights / 'train_config.json'
    if args.evaluate_only:
        # report the training setup of the saved weights, not the defaults
        vars(args).update(json.loads(config.read_text()))
    else:
        images, labels = make_dataset(args.train, (96, 96), seed=args.seed + 1)
        config.write_text(json.dumps({'train': args.train, 'epochs': args.epochs, 'seed': args.seed}))
    test_images, test_labels = make_dataset(args.test, (128, 128), seed=args.seed + 2)

    probs, table, per_image = {}, [], {}
    nets = {name: cls() for name, cls in ARCHITECTURES.items()}
    nets['AE 2019 weights'] = models.LegacyAE()
    for name, net in nets.items():
        saved = weights / f'{name.replace(" ", "_").lower()}.pt'
        if args.evaluate_only and name in ARCHITECTURES and not saved.exists():
            log(f'{name}: skipped, {saved.name} not found (train without --evaluate-only)')
            continue
        log(f'{name}: {models.n_params(net):,} parameters')
        if name == 'AE 2019 weights':
            with torch.no_grad():
                prob = net.eval()(torch.from_numpy(test_images)[:, None])[:, 0].numpy()
        else:
            if args.evaluate_only:
                net.load_state_dict(torch.load(saved, weights_only=True))
            else:
                train(net, images, labels, args.epochs, log=log)
                torch.save(net.state_dict(), saved)
            prob = models.predict(net, test_images)
        probs[name] = prob
        per_image[name] = evaluate(prob, test_labels)
        mean = {k: np.mean([r[k] for r in per_image[name]]) for k in per_image[name][0]}
        table.append((name, models.n_params(net), mean))
        log(f'  test: ' + '  '.join(f'{k} {v:.2f}' for k, v in mean.items()))

    lines = ['| model | parameters | precision | recall | F1 | Jaccard | SSIM |',
             '|---|---|---|---|---|---|---|']
    for name, count, m in table:
        lines.append(f'| {name} | {count:,} | {m["precision"]:.2f} | {m["recall"]:.2f} | '
                     f'{m["f1"]:.2f} | {m["jaccard"]:.2f} | {m["ssim"]:.2f} |')
    note = (f'\nSynthetic test set: {args.test} sections 128x128. Training: {args.train} '
            f'sections 96x96, {args.epochs} epochs, seed {args.seed}. '
            'The 2019 weights were trained on F3 and are not retrained.\n')
    (RESULTS / 'metrics.md').write_text('\n'.join(lines) + '\n' + note, encoding='utf-8')

    shown = 6
    fig, ax = plt.subplots(len(probs) + 1, shown, figsize=(2.3 * shown, 2.4 * (len(probs) + 1)))
    for j in range(shown):
        ax[0, j].imshow(test_images[j], cmap='gray')
        ax[0, j].contour(test_labels[j], levels=[0.5], colors='red', linewidths=0.6)
        ax[0, j].set_title('truth', fontsize=9)
    for i, (name, prob) in enumerate(probs.items(), start=1):
        for j in range(shown):
            ax[i, j].imshow(test_images[j], cmap='gray')
            ax[i, j].imshow(np.ma.masked_less(prob[j], 0.2), cmap='Greens', vmin=0, vmax=1)
            r = per_image[name][j]
            ax[i, j].set_title(f'{name}\nF1 {r["f1"]:.2f} / SSIM {r["ssim"]:.2f}', fontsize=8)
    for a in ax.flat:
        a.set_xticks([])
        a.set_yticks([])
    fig.tight_layout()
    fig.savefig(RESULTS / 'comparison_examples.png', dpi=95)

    fig, (left, right) = plt.subplots(1, 2, figsize=(11, 4.5))
    for name, prob in probs.items():
        rec, prec = pr_curve(prob, test_labels).T
        left.plot(rec, prec, label=name)
        right.scatter([r['ssim'] for r in per_image[name]], [r['f1'] for r in per_image[name]],
                      s=8, alpha=0.4, label=name)
    left.set_xlabel('recall')
    left.set_ylabel('precision')
    right.set_xlabel('SSIM')
    right.set_ylabel('F1')
    for a in (left, right):
        a.grid(alpha=0.3)
        a.legend(fontsize=8)
    fig.tight_layout()
    fig.savefig(RESULTS / 'pr_and_f1_ssim.png', dpi=100)


if __name__ == '__main__':
    main()
